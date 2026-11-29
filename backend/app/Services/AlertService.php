<?php

namespace App\Services;

use App\Models\Debt;
use App\Models\Invoice;
use App\Models\Payment;
use App\Models\Product;
use App\Models\PurchaseInvoice;
use App\Models\SaleReturn;
use App\Models\Store;
use App\Models\Supplier;
use App\Support\BusinessClock;
use App\Support\Money;
use App\Support\SubscriptionAccess;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;

/**
 * What the phone's notifications say (morning summary, debts due, suppliers not paid, low stock,
 * subscription, end of day). The app asks for it a few times a day and decides on its own what to
 * show, so nothing here is sent or stored. Money figures are for the owner and managers only.
 */
class AlertService
{
    /** A supplier is reminded about once its oldest unpaid delivery is this many days old. */
    public const SUPPLIER_LATE_DAYS = 7;

    /** Enough product ids for the app to tell which products are newly low since its last notice. */
    private const LOW_IDS_LIMIT = 500;

    public function __construct(
        private readonly DashboardService $dashboard,
        private readonly DebtService $debts,
    ) {}

    public function alerts(Store $store, bool $withMoney): array
    {
        $clock = BusinessClock::forStore($store);
        $today = $this->dashboard->dashboard($store, 'today', $withMoney);

        return [
            'date' => $clock->now()->toDateString(),
            'timezone' => $clock->timezone(),
            'generated_at' => now()->toIso8601String(),
            'debts' => $withMoney ? $this->debtAlerts($store, $clock, $today) : null,
            'sales' => $withMoney ? $this->salesAlerts($store->id, $clock, $today) : null,
            'suppliers' => $withMoney ? $this->supplierAlerts($store, $clock, $today) : null,
            'stock' => $this->stockAlerts($store, $today),
            // A guest's sample store has no subscription to renew.
            'subscription' => $withMoney && !$store->isDemo() ? $this->subscriptionAlert($store) : null,
        ];
    }

    private function debtAlerts(Store $store, BusinessClock $clock, array $today): array
    {
        $yesterday = $clock->now()->subDay();
        [$from, $to] = BusinessClock::toUtc($yesterday->startOfDay(), $yesterday->endOfDay());

        // What moved the customers' debts yesterday: new debts (less those voided the same day),
        // repayments and goods brought back against a debt.
        $added = Money::sub(
            Money::sum(Debt::query()->where('store_id', $store->id)->whereBetween('created_at', [$from, $to])->pluck('amount')),
            Money::sum(Debt::query()->where('store_id', $store->id)->where('status', Debt::STATUS_CANCELLED)
                ->whereHas('invoice', fn(Builder $q) => $q->whereBetween('voided_at', [$from, $to]))->pluck('amount')),
        );
        $collected = Money::sum(Payment::query()
            ->whereHas('debt', fn(Builder $q) => $q->where('store_id', $store->id))
            ->where('is_reversed', false)
            ->whereBetween('paid_at', [$from, $to])
            ->pluck('amount'));
        $returned = Money::sum(SaleReturn::query()->where('store_id', $store->id)->notVoided()
            ->whereBetween('created_at', [$from, $to])->pluck('debt_reduction'));

        $overdue = $this->debts->query($store, 'overdue');

        return [
            'total_remaining' => $today['summary']['total_remaining_debt'],
            'customers' => $today['customers']['with_outstanding_debts'],
            'yesterday' => [
                'added' => $added,
                'collected' => $collected,
                'returned' => $returned,
                'net' => Money::sub(Money::sub($added, $collected), $returned),
            ],
            'due_today' => $today['insights']['due_today'],
            'overdue' => $today['insights']['overdue'] + [
                'customers' => (clone $overdue)->distinct()->count('customer_id'),
            ],
        ];
    }

    private function salesAlerts(int $storeId, BusinessClock $clock, array $today): array
    {
        $yesterday = $clock->now()->subDay();
        $sales = Invoice::query()
            ->where('store_id', $storeId)
            ->where('status', Invoice::STATUS_ACTIVE)
            ->where('source', 'sale')
            ->whereBetween('created_at', BusinessClock::toUtc($yesterday->startOfDay(), $yesterday->endOfDay()))
            ->pluck('total_amount');

        return [
            'yesterday' => ['total' => Money::sum($sales), 'count' => $sales->count()],
            'today' => [
                'total' => $today['summary']['net_sales'],
                'count' => $today['summary']['invoices_count'],
                'collected' => $today['collections']['net'],
                'net_profit' => $today['profit']['net'] ?? null,
                'uncosted_lines' => $today['profit']['uncosted_lines'] ?? 0,
                'money_in' => $today['money_in'] ?? [],
            ],
        ];
    }

    /**
     * Payments go on the supplier, not on a delivery, so they pay off the oldest deliveries first:
     * what is still owed is the newest deliveries adding up to the balance, and the oldest of those
     * says how long the supplier has been waiting.
     */
    private function supplierAlerts(Store $store, BusinessClock $clock, array $today): array
    {
        $todayStart = $clock->now()->startOfDay();
        $owing = Supplier::query()->forStore($store->id)->withBalance()->get()
            ->map(fn(Supplier $s) => [$s, Money::sub(Money::sub($s->purchased, $s->paid), $s->returned)])
            ->filter(fn(array $row) => Money::isPositive($row[1]));

        $deliveries = PurchaseInvoice::query()
            ->whereIn('supplier_id', $owing->map(fn(array $row) => $row[0]->id)->values())
            ->notVoided()
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get(['id', 'supplier_id', 'total', 'created_at'])
            ->groupBy('supplier_id');

        $late = [];
        foreach ($owing as [$supplier, $balance]) {
            $left = $balance;
            $oldest = null;
            foreach ($deliveries->get($supplier->id, collect()) as $invoice) {
                $oldest = $invoice->created_at;
                $left = Money::sub($left, $invoice->total);
                if (!Money::isPositive($left)) {
                    break;
                }
            }
            if ($oldest === null) {
                continue;
            }
            $since = CarbonImmutable::parse($oldest)->setTimezone($clock->timezone())->startOfDay();
            $days = (int) $since->diffInDays($todayStart);
            if ($days >= self::SUPPLIER_LATE_DAYS) {
                $late[] = [
                    'id' => $supplier->id,
                    'name' => $supplier->name,
                    'balance' => $balance,
                    'unpaid_since' => $since->toDateString(),
                    'days' => $days,
                ];
            }
        }
        usort($late, fn(array $a, array $b) => $b['days'] <=> $a['days'] ?: $a['id'] <=> $b['id']);

        return [
            'owed_total' => $today['purchases']['owed_to_suppliers'] ?? Money::sum($owing->map(fn(array $row) => $row[1])),
            'owing_count' => $owing->count(),
            'late_after_days' => self::SUPPLIER_LATE_DAYS,
            'late_count' => count($late),
            'late_amount' => Money::sum(array_column($late, 'balance')),
            'late' => array_slice($late, 0, 20),
        ];
    }

    private function stockAlerts(Store $store, array $today): array
    {
        $low = Product::query()->forStore($store->id)->active()->whereColumn('current_stock', '<=', 'minimum_stock');

        return [
            'low_count' => $today['insights']['low_stock']['count'],
            'out_count' => Product::query()->forStore($store->id)->active()->where('current_stock', '<=', 0)->count(),
            'items' => $today['insights']['low_stock']['items'],
            'low_ids' => (clone $low)->orderBy('id')->limit(self::LOW_IDS_LIMIT)->pluck('id')->all(),
        ];
    }

    private function subscriptionAlert(Store $store): array
    {
        $summary = SubscriptionAccess::summary($store);

        return [
            'state' => $summary['state'],
            'lifecycle' => $summary['lifecycle'],
            'days_left' => $summary['days_left'],
        ];
    }
}
