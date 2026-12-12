<?php

namespace App\Services;

use App\Models\Customer;
use App\Models\Debt;
use App\Models\Invoice;
use App\Models\InvoiceItem;
use App\Models\Obligation;
use App\Models\Payment;
use App\Models\Product;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseReturn;
use App\Models\SaleReturn;
use App\Models\SaleReturnItem;
use App\Models\Store;
use App\Models\SupplierPayment;
use App\Support\BusinessClock;
use App\Support\Money;
use App\Support\Quantity;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

class DashboardService
{
    public function __construct(private readonly DebtService $debts) {}

    public function dashboard(Store $store, string $period, bool $withCosts = false): array
    {
        $storeId = $store->id;
        $clock = BusinessClock::forStore($store);
        [$from, $to] = $clock->periodBounds($period);

        $invoiceMetrics = $this->invoiceMetrics($storeId, $from, $to);
        $paymentMetrics = $this->paymentMetrics($storeId, $clock, $from, $to);
        $debtMetrics = $this->debtMetrics($storeId);
        $customerMetrics = $this->customerMetrics($storeId);
        // US-0801 AC5: debts created in the period minus those cancelled by a void in the period.
        $invoiceMetrics['new_debt'] = $this->newDebt($storeId, $from, $to);
        $insights = $this->insights($store);
        $returns = $this->returnMetrics($storeId, $from, $to);
        $atSale = $invoiceMetrics['collected_at_sale'];
        $collected = Money::add($atSale, $paymentMetrics['total_collected']);

        return [
            'period' => [
                'key' => $period,
                'from' => $from->toISOString(),
                'to' => $to->toISOString(),
                'timezone' => $clock->timezone(),
            ],
            'summary' => [
                'total_sales' => $invoiceMetrics['total_sales'],
                'net_sales' => Money::sub($invoiceMetrics['total_sales'], $returns['total']),
                'cash_sales' => $invoiceMetrics['cash_sales'],
                'credit_sales' => $invoiceMetrics['credit_sales'],
                // D-08: money taken at the till vs. what the period's sales left on credit.
                'collected_at_sale' => $invoiceMetrics['collected_at_sale'],
                'new_debt' => $invoiceMetrics['new_debt'],
                'total_collected_payments' => $paymentMetrics['total_collected'],
                'total_remaining_debt' => $debtMetrics['total_remaining'],
                'customers_count' => $customerMetrics['total'],
                'invoices_count' => $invoiceMetrics['sales_count'],
                'low_stock_count' => $insights['low_stock']['count'],
            ],
            // US-0801 AC1: money in at the till vs repayments of debts, and their total.
            'collections' => [
                'at_sale' => $atSale,
                'debt_repayments' => $paymentMetrics['total_collected'],
                'total' => $collected,
                // What stayed in the till after cash refunds to customers.
                'refunded' => $returns['refunded'],
                'net' => Money::sub($collected, $returns['refunded']),
            ],
            // AC4: returns are their own figure; voided sales are already out of the totals.
            'returns' => $returns,
            // Owner / Manager only, like the suppliers themselves.
            'purchases' => $withCosts ? $this->purchaseMetrics($storeId, $from, $to) : null,
            // «صافي الربح»: what the period earned past the goods' cost and the running costs.
            'profit' => $withCosts ? $this->profitMetrics($storeId, $clock, $from, $to) : null,
            // «التحصيل حسب الحساب»: where the money of the period went (owner / manager).
            'money_in' => $withCosts ? $this->moneyIn($storeId, $from, $to) : null,
            'insights' => $insights,
            'customers' => $customerMetrics,
            'invoices' => [
                'total' => $invoiceMetrics['total'],
                'cash' => $invoiceMetrics['cash'],
                'debt' => $invoiceMetrics['debt'],
                'total_value' => $invoiceMetrics['total_value'],
            ],
            'sales' => [
                'total' => $invoiceMetrics['total_sales'],
                'cash' => $invoiceMetrics['cash_sales'],
                'credit' => $invoiceMetrics['credit_sales'],
            ],
            'payments' => [
                'total_collected' => $paymentMetrics['total_collected'],
                'count' => $paymentMetrics['count'],
                'today' => $paymentMetrics['today'],
                'this_month' => $paymentMetrics['this_month'],
            ],
            'debts' => $debtMetrics,
            'charts' => [
                'sales' => $this->salesChart($storeId, $clock, $from, $to, $period),
                'payments' => $this->paymentsChart($storeId, $clock, $from, $to, $period),
                // W-05 «اليوم حسب الساعة»: only for period=today.
                'sales_hourly' => $period === 'today' ? $this->hourlySales($storeId, $clock, $from, $to) : null,
            ],
            'recent_invoices' => $this->recentInvoices($storeId, $from, $to),
            'recent_payments' => $this->recentPayments($storeId, $from, $to),
        ];
    }

    private function newDebt(int $storeId, CarbonImmutable $from, CarbonImmutable $to): string
    {
        $range = BusinessClock::toUtc($from, $to);
        $created = Debt::query()->where('store_id', $storeId)->whereBetween('created_at', $range)->pluck('amount');
        $cancelled = Debt::query()
            ->where('store_id', $storeId)
            ->where('status', Debt::STATUS_CANCELLED)
            ->whereHas('invoice', fn(Builder $q) => $q->whereBetween('voided_at', $range))
            ->pluck('amount');

        return Money::sub(Money::sum($created), Money::sum($cancelled));
    }

    /** @return array{count: int, total: string, debt_reduction: string, credit_restored: string, refunded: string} */
    private function returnMetrics(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $returns = SaleReturn::query()
            ->where('store_id', $storeId)
            ->notVoided()
            ->whereBetween('created_at', BusinessClock::toUtc($from, $to))
            ->get(['total_amount', 'debt_reduction', 'credit_restored', 'refund_amount']);

        return [
            'count' => $returns->count(),
            'total' => Money::sum($returns->pluck('total_amount')),
            'debt_reduction' => Money::sum($returns->pluck('debt_reduction')),
            'credit_restored' => Money::sum($returns->pluck('credit_restored')),
            'refunded' => Money::sum($returns->pluck('refund_amount')),
        ];
    }

    /**
     * Net profit of the period, away from the capital in stock:
     *   sales profit   = each sold line's total − its pieces (or kg) × the cost when sold,
     *   − discounts given on the period's invoices,
     *   − the profit of goods customers brought back in the period,
     *   − each day's share of the active obligations (rent, electricity, salaries…).
     * A line whose product has no cost price cannot be priced: it stays out and is counted in
     * `uncosted_lines`, so the app can say the figure is missing something. Older lines without a
     * cost snapshot use the product's current cost.
     *
     * @return array{sales_profit: string, discounts: string, returns_profit: string, obligations: string, net: string, uncosted_lines: int}
     */
    private function profitMetrics(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $invoices = $this->invoicesBetween($storeId, $from, $to)
            ->where('source', 'sale')
            ->with('items.product:id,cost_price')
            ->get(['id', 'discount_amount']);

        $salesProfit = '0.00';
        $uncosted = 0;
        foreach ($invoices as $invoice) {
            foreach ($invoice->items as $item) {
                $cost = $this->unitCost($item);
                if ($cost === null) {
                    $uncosted++;

                    continue;
                }
                $salesProfit = Money::add(
                    $salesProfit,
                    Money::sub($item->total, Money::times($cost, $item->baseQuantity((string) $item->quantity))),
                );
            }
        }
        $discounts = Money::sum($invoices->pluck('discount_amount'));

        $returnsProfit = '0.00';
        $returnItems = SaleReturnItem::query()
            ->whereHas('saleReturn', fn(Builder $q) => $q->where('store_id', $storeId)->notVoided()
                ->whereBetween('created_at', BusinessClock::toUtc($from, $to)))
            ->with('invoiceItem.product:id,cost_price')
            ->get();
        foreach ($returnItems as $returned) {
            $cost = $returned->invoiceItem ? $this->unitCost($returned->invoiceItem) : null;
            if ($cost === null) {
                continue;
            }
            // Back on the shelf: the sale's profit is undone. Damaged: the refund is all lost,
            // since the goods' cost was spent and nothing returns to stock.
            $lost = $returned->damaged
                ? Money::of($returned->total)
                : Money::sub($returned->total, Money::times($cost, $returned->invoiceItem->baseQuantity((string) $returned->quantity)));
            $returnsProfit = Money::add($returnsProfit, $lost);
        }

        $obligations = $this->obligationsCost($storeId, $clock, $from, $to);
        $net = Money::sub(Money::sub(Money::sub($salesProfit, $discounts), $returnsProfit), $obligations);

        return [
            'sales_profit' => $salesProfit,
            'discounts' => $discounts,
            'returns_profit' => $returnsProfit,
            'obligations' => $obligations,
            'net' => $net,
            'uncosted_lines' => $uncosted,
        ];
    }

    /**
     * Money taken in the period, by payment method and by the store's account it went to: what was
     * paid at the till on the period's sales plus the debt repayments. A transfer recorded before
     * accounts were kept has `account: null`. Largest first.
     *
     * @return list<array{method: string, account: ?array{id: int, name: ?string, identifier: ?string}, sales: string, repayments: string, total: string}>
     */
    private function moneyIn(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $sales = $this->invoicesBetween($storeId, $from, $to)
            ->where('source', 'sale')
            ->where('paid_amount', '>', 0)
            ->get(['payment_method', 'receiving_account_id', 'account_snapshot_name', 'account_snapshot_identifier', 'paid_amount'])
            ->map(fn(Invoice $i) => [$i->payment_method ?? 'cash', $i->receiving_account_id, $i->account_snapshot_name, $i->account_snapshot_identifier, 'sales', $i->paid_amount]);

        $repayments = $this->collectedBetween($storeId, $from, $to)
            ->get(['method', 'receiving_account_id', 'account_snapshot_name', 'account_snapshot_identifier', 'amount'])
            ->map(fn(Payment $p) => [$p->method ?? 'cash', $p->receiving_account_id, $p->account_snapshot_name, $p->account_snapshot_identifier, 'repayments', $p->amount]);

        $rows = [];
        foreach ($sales->concat($repayments) as [$method, $accountId, $name, $identifier, $kind, $amount]) {
            // Cash never has an account; a transfer is kept apart per account.
            $key = $method === 'cash' ? 'cash' : $method . ':' . ($accountId ?? '-');
            $rows[$key] ??= [
                'method' => $method,
                'account' => $method === 'cash' || $accountId === null ? null : ['id' => (int) $accountId, 'name' => $name, 'identifier' => $identifier],
                'sales' => '0.00',
                'repayments' => '0.00',
                'total' => '0.00',
            ];
            $rows[$key][$kind] = Money::add($rows[$key][$kind], $amount);
            $rows[$key]['total'] = Money::add($rows[$key]['total'], $amount);
        }

        $rows = array_values($rows);
        usort($rows, fn(array $a, array $b) => Money::compare($b['total'], $a['total']));

        return $rows;
    }

    /** Cost per piece (or kg) of a sold line: its snapshot, else the product's cost now. */
    private function unitCost(InvoiceItem $item): ?string
    {
        $cost = $item->unit_cost ?? $item->product?->cost_price;

        return $cost === null ? null : Money::of($cost);
    }

    /** The active obligations' shares for each local day of the period (today: one day). */
    private function obligationsCost(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to): string
    {
        $obligations = Obligation::query()->forStore($storeId)->where('active', true)->get();
        if ($obligations->isEmpty()) {
            return '0.00';
        }

        // Never past today: a month's view charges the days that have happened.
        $last = $to->min($clock->now())->startOfDay();
        $total = '0';
        for ($day = $from->startOfDay(); $day <= $last; $day = $day->addDay()) {
            foreach ($obligations as $obligation) {
                $total = bcadd($total, $obligation->shareOn($day), 6);
            }
        }

        return Money::of($total);
    }

    /** The period's purchases and goods sent back, and what the store owes all its suppliers now. */
    private function purchaseMetrics(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $range = BusinessClock::toUtc($from, $to);
        // Voided deliveries, returns and payments leave every figure (they stay in the registers).
        $invoices = PurchaseInvoice::query()->where('store_id', $storeId)->notVoided();
        $returns = PurchaseReturn::query()->where('store_id', $storeId)->notVoided();
        $period = (clone $invoices)->whereBetween('created_at', $range)->pluck('total');
        $sentBack = (clone $returns)->whereBetween('created_at', $range)->pluck('total_amount');
        $paid = SupplierPayment::query()->where('store_id', $storeId)->notVoided()->pluck('amount');

        return [
            'total' => Money::sum($period),
            'count' => $period->count(),
            'returns_total' => Money::sum($sentBack),
            'returns_count' => $sentBack->count(),
            'owed_to_suppliers' => Money::sub(
                Money::sub(Money::sum($invoices->pluck('total')), Money::sum($paid)),
                Money::sum($returns->pluck('balance_reduction')),
            ),
        ];
    }

    /** US-0801 AC2–AC3: the cards that tell the owner what needs attention now. */
    private function insights(Store $store): array
    {
        $overdue = $this->debts->query($store, 'overdue');
        $dueToday = $this->debts->query($store, 'due_today');
        $low = Product::query()->forStore($store->id)->active()->whereColumn('current_stock', '<=', 'minimum_stock');

        return [
            'overdue' => ['count' => (clone $overdue)->count(), 'amount' => Money::sum((clone $overdue)->pluck('remaining_amount'))],
            'due_today' => ['count' => (clone $dueToday)->count(), 'amount' => Money::sum((clone $dueToday)->pluck('remaining_amount'))],
            'low_stock' => [
                'count' => (clone $low)->count(),
                'items' => (clone $low)->orderBy('current_stock')->orderBy('name')->limit(5)->get()
                    ->map(fn(Product $p) => [
                        'id' => $p->id,
                        'name' => $p->name,
                        'unit' => $p->unit,
                        'current_stock' => Quantity::format($p->current_stock, $p->unit),
                        'minimum_stock' => Quantity::format($p->minimum_stock, $p->unit),
                    ])->values(),
            ],
            'negative_stock' => ['count' => Product::query()->forStore($store->id)->active()->where('current_stock', '<', 0)->count()],
            'top_balances' => $this->debts->balances($store, 5),
        ];
    }

    private function invoicesBetween(int $storeId, CarbonImmutable $from, CarbonImmutable $to): Builder
    {
        // A voided sale never happened for the numbers (US-0503).
        return Invoice::query()
            ->where('store_id', $storeId)
            ->where('status', Invoice::STATUS_ACTIVE)
            ->whereBetween('created_at', BusinessClock::toUtc($from, $to));
    }

    private function invoiceMetrics(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $invoices = $this->invoicesBetween($storeId, $from, $to)
            ->get(['total_amount', 'paid_amount', 'has_debt', 'source']);

        $sales = $invoices->filter(fn(Invoice $invoice) => $invoice->source?->value === 'sale');
        $collected = Money::sum($sales->pluck('paid_amount'));

        return [
            'collected_at_sale' => $collected,
            'new_debt' => Money::sub(Money::sum($sales->pluck('total_amount')), $collected),
            'total' => $invoices->count(),
            'sales_count' => $sales->count(),
            'cash' => $invoices->where('has_debt', false)->count(),
            'debt' => $invoices->where('has_debt', true)->count(),
            'total_value' => Money::sum($invoices->pluck('total_amount')),
            'total_sales' => Money::sum($sales->pluck('total_amount')),
            'cash_sales' => Money::sum($sales->where('has_debt', false)->pluck('total_amount')),
            'credit_sales' => Money::sum($sales->where('has_debt', true)->pluck('total_amount')),
        ];
    }

    /** Money customers paid after the sale, credit they left included; a payment from credit moved no money. */
    private function paymentQuery(int $storeId): Builder
    {
        return Payment::query()
            ->where('payments.store_id', $storeId)
            ->where('payments.method', '<>', Payment::METHOD_CREDIT);
    }

    private function collectedBetween(int $storeId, CarbonImmutable $from, CarbonImmutable $to): Builder
    {
        return $this->paymentQuery($storeId)
            ->where('is_reversed', false)
            ->whereBetween('paid_at', BusinessClock::toUtc($from, $to));
    }

    private function paymentMetrics(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $now = $clock->now();
        $period = $this->collectedBetween($storeId, $from, $to)->pluck('amount');

        return [
            'total_collected' => Money::sum($period),
            'count' => $period->count(),
            'today' => Money::sum(
                $this->collectedBetween($storeId, $now->startOfDay(), $now->endOfDay())->pluck('amount')
            ),
            'this_month' => Money::sum(
                $this->collectedBetween($storeId, $now->startOfMonth(), $now->endOfMonth())->pluck('amount')
            ),
        ];
    }

    private function debtMetrics(int $storeId): array
    {
        $query = Debt::query()->where('store_id', $storeId)->where('status', '<>', Debt::STATUS_CANCELLED);
        $statuses = (clone $query)->select('status')->selectRaw('COUNT(*) as count')->groupBy('status')->pluck('count', 'status');

        return [
            'total_debt' => Money::sum((clone $query)->pluck('amount')),
            'total_remaining' => Money::sum((clone $query)->pluck('remaining_amount')),
            'paid_count' => (int) ($statuses['paid'] ?? 0),
            'partially_paid_count' => (int) ($statuses['partially_paid'] ?? 0),
            'unpaid_count' => (int) ($statuses['unpaid'] ?? 0),
        ];
    }

    private function customerMetrics(int $storeId): array
    {
        $customers = Customer::query()->where('store_id', $storeId);

        return [
            'total' => (int) (clone $customers)->count(),
            'with_outstanding_debts' => (int) (clone $customers)->whereHas(
                'invoices.debt',
                fn(Builder $query) =>
                $query->where('store_id', $storeId)->where('remaining_amount', '>', 0)
            )->count(),
        ];
    }

    /**
     * Sales per local day (or month for this_year), bucketed in the store timezone.
     */
    private function salesChart(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to, string $period): array
    {
        $rows = $this->invoicesBetween($storeId, $from, $to)
            ->where('source', 'sale')
            ->toBase()
            ->get(['created_at', 'total_amount', 'has_debt']);

        $byBucket = $this->groupByLocalBucket($rows, $clock, 'created_at', $period);

        return $this->buckets($from, $to, $period, function (string $key, string $label) use ($byBucket): array {
            $bucket = $byBucket->get($key, collect());

            return [
                $label => $key,
                'amount' => Money::sum($bucket->pluck('total_amount')),
                'cash_amount' => Money::sum($bucket->filter(fn($row) => !(bool) $row->has_debt)->pluck('total_amount')),
                'credit_amount' => Money::sum($bucket->filter(fn($row) => (bool) $row->has_debt)->pluck('total_amount')),
            ];
        });
    }

    /** Sales per local hour of today (24 buckets, "00"–"23"), in the store timezone. */
    private function hourlySales(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $byHour = $this->invoicesBetween($storeId, $from, $to)
            ->where('source', 'sale')
            ->toBase()
            ->get(['created_at', 'total_amount'])
            ->groupBy(fn($row) => CarbonImmutable::parse($row->created_at, 'UTC')->setTimezone($clock->timezone())->format('H'));

        return array_map(fn(int $hour) => [
            'hour' => sprintf('%02d', $hour),
            'amount' => Money::sum($byHour->get(sprintf('%02d', $hour), collect())->pluck('total_amount')),
        ], range(0, 23));
    }

    private function paymentsChart(int $storeId, BusinessClock $clock, CarbonImmutable $from, CarbonImmutable $to, string $period): array
    {
        $rows = $this->collectedBetween($storeId, $from, $to)
            ->toBase()
            ->get(['paid_at', 'amount']);

        $byBucket = $this->groupByLocalBucket($rows, $clock, 'paid_at', $period);

        return $this->buckets($from, $to, $period, fn(string $key, string $label): array => [
            $label => $key,
            'amount' => Money::sum($byBucket->get($key, collect())->pluck('amount')),
        ]);
    }

    private function groupByLocalBucket(Collection $rows, BusinessClock $clock, string $column, string $period): Collection
    {
        return $rows->groupBy(function ($row) use ($clock, $column, $period) {
            $date = $clock->localDate($row->{$column});

            return $period === 'this_year' ? substr($date, 0, 7) : $date;
        });
    }

    private function buckets(CarbonImmutable $from, CarbonImmutable $to, string $period, callable $format): array
    {
        $dates = [];
        $yearly = $period === 'this_year';
        $date = $yearly ? $from->startOfMonth() : $from->startOfDay();
        $lastDate = $yearly ? $to->startOfMonth() : $to->startOfDay();

        while ($date <= $lastDate) {
            $dates[] = $yearly
                ? $format($date->format('Y-m'), 'month')
                : $format($date->format('Y-m-d'), 'date');
            $date = $yearly ? $date->addMonth() : $date->addDay();
        }

        return $dates;
    }

    private function recentInvoices(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        return $this->invoicesBetween($storeId, $from, $to)
            ->with(['customer:id,name', 'debt:id,invoice_id,status'])->latest('created_at')->limit(10)->get()
            ->map(fn(Invoice $invoice) => [
                'id' => $invoice->id,
                'customer' => $invoice->customer ? ['id' => $invoice->customer->id, 'name' => $invoice->customer->name] : null,
                'total_amount' => Money::of($invoice->total_amount),
                'type' => $invoice->has_debt ? 'credit' : 'cash',
                'source' => $invoice->source?->value ?? $invoice->source,
                'status' => $invoice->has_debt ? ($invoice->debt?->status ?? 'unpaid') : 'cash',
                'created_at' => $invoice->created_at?->toISOString(),
            ])->all();
    }

    private function recentPayments(int $storeId, CarbonImmutable $from, CarbonImmutable $to): array
    {
        return $this->paymentQuery($storeId)->whereBetween('paid_at', BusinessClock::toUtc($from, $to))
            ->with('customer:id,name')->latest('paid_at')->limit(10)->get()
            ->map(fn(Payment $payment) => [
                'id' => $payment->id,
                'customer' => $payment->customer ? [
                    'id' => $payment->customer->id,
                    'name' => $payment->customer->name,
                ] : null,
                'amount' => Money::of($payment->amount),
                'method' => $payment->method,
                'paid_at' => $payment->paid_at?->toISOString(),
                'is_reversed' => (bool) $payment->is_reversed,
                'status' => $payment->is_reversed ? 'reversed' : 'active',
            ])->all();
    }
}
