<?php

namespace App\Services;

use App\Models\Invoice;
use App\Models\Payment;
use App\Models\ReceivingAccount;
use App\Models\Store;
use App\Models\SupplierPayment;
use App\Support\BusinessClock;
use App\Support\Money;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;

/**
 * The store's transfer accounts (PalPay, Jawwal Pay, Bank of Palestine) as ledgers: money in from
 * sales paid by transfer and debt repayments, money out to suppliers. Balance = what was in the
 * account before the app + everything in − everything out. Voided sales, reversed repayments and
 * voided supplier payments never count.
 */
class AccountLedgerService
{
    public const PERIODS = ['today', 'this_week', 'this_month'];

    /** Every active account with its balance and the in / out of today, this week and this month. */
    public function summary(Store $store): array
    {
        $clock = BusinessClock::forStore($store);
        $accounts = ReceivingAccount::query()->forStore($store->id)->where('active', true)
            ->orderBy('provider')->orderBy('account_name')->get();

        $allTime = $this->totals($store->id, null, null);
        $periods = [];
        foreach (self::PERIODS as $period) {
            [$from, $to] = $clock->periodBounds($period);
            $periods[$period] = $this->totals($store->id, $from, $to);
        }

        return $accounts->map(fn(ReceivingAccount $account) => $this->row($account, $allTime, $periods))->all();
    }

    /** One account: its row, and every movement of the period, newest first. */
    public function movements(Store $store, ReceivingAccount $account, string $period): array
    {
        $clock = BusinessClock::forStore($store);
        [$from, $to] = $clock->periodBounds($period);
        $utc = BusinessClock::toUtc($from, $to);
        $id = $account->id;

        $sales = $this->sales($store->id)->where('receiving_account_id', $id)
            ->whereBetween('created_at', $utc)->with('customer')->latest('id')->limit(300)->get()
            ->map(fn(Invoice $i) => [
                'kind' => 'sale',
                'direction' => 'in',
                'id' => $i->id,
                'at' => $i->created_at,
                'amount' => Money::of($i->paid_amount),
                'name' => $i->customer?->name,
            ]);

        $repayments = $this->repayments($store->id)->where('receiving_account_id', $id)
            ->whereBetween('paid_at', $utc)->with('customer')->latest('id')->limit(300)->get()
            ->map(fn(Payment $p) => [
                'kind' => 'repayment',
                'direction' => 'in',
                'id' => $p->id,
                'at' => $p->paid_at,
                'amount' => Money::of($p->amount),
                'name' => $p->customer?->name,
            ]);

        $toSuppliers = $this->supplierPayments($store->id)->where('receiving_account_id', $id)
            ->whereBetween('created_at', $utc)->with('supplier')->latest('id')->limit(300)->get()
            ->map(fn(SupplierPayment $p) => [
                'kind' => 'supplier_payment',
                'direction' => 'out',
                'id' => $p->id,
                'at' => $p->created_at,
                'amount' => Money::of($p->amount),
                'name' => $p->supplier?->name,
                'supplier_id' => $p->supplier_id,
            ]);

        $movements = $sales->concat($repayments)->concat($toSuppliers)
            ->sortByDesc(fn(array $m) => $m['at']?->getTimestamp() ?? 0)
            ->values();

        $allTime = $this->totals($store->id, null, null, $id);
        $periods = [];
        foreach (self::PERIODS as $key) {
            [$f, $t] = $clock->periodBounds($key);
            $periods[$key] = $this->totals($store->id, $f, $t, $id);
        }

        return [
            'account' => $this->row($account, $allTime, $periods),
            'period' => ['key' => $period, 'from' => $from->toISOString(), 'to' => $to->toISOString()],
            'in' => Money::sum($movements->where('direction', 'in')->pluck('amount')),
            'out' => Money::sum($movements->where('direction', 'out')->pluck('amount')),
            'movements' => $movements->all(),
        ];
    }

    /** What an account holds now (used when paying a supplier from it). */
    public function balance(ReceivingAccount $account): string
    {
        $totals = $this->totals($account->store_id, null, null, $account->id);

        return $this->balanceOf($account, $totals);
    }

    private function row(ReceivingAccount $account, array $allTime, array $periods): array
    {
        $in = $allTime['in'][$account->id] ?? '0.00';
        $out = $allTime['out'][$account->id] ?? '0.00';

        return [
            'id' => $account->id,
            'provider' => $account->provider,
            'account_name' => $account->account_name,
            'account_identifier' => $account->account_identifier,
            'opening_balance' => Money::of($account->opening_balance),
            'total_in' => Money::of($in),
            'total_out' => Money::of($out),
            'balance' => $this->balanceOf($account, $allTime),
            'periods' => array_map(fn(array $totals) => [
                'in' => Money::of($totals['in'][$account->id] ?? 0),
                'out' => Money::of($totals['out'][$account->id] ?? 0),
            ], $periods),
        ];
    }

    private function balanceOf(ReceivingAccount $account, array $totals): string
    {
        return Money::sub(
            Money::add($account->opening_balance, $totals['in'][$account->id] ?? 0),
            $totals['out'][$account->id] ?? 0,
        );
    }

    /**
     * In and out per account id between two local moments (null: since the start).
     *
     * @return array{in: array<int, string>, out: array<int, string>}
     */
    private function totals(int $storeId, ?CarbonImmutable $from, ?CarbonImmutable $to, ?int $accountId = null): array
    {
        $utc = $from !== null && $to !== null ? BusinessClock::toUtc($from, $to) : null;
        $sum = function (Builder $query, string $column, string $at) use ($utc, $accountId): array {
            return $query
                ->whereNotNull('receiving_account_id')
                ->when($accountId !== null, fn(Builder $q) => $q->where('receiving_account_id', $accountId))
                ->when($utc !== null, fn(Builder $q) => $q->whereBetween($at, $utc))
                ->selectRaw("receiving_account_id, SUM({$column}) as total")
                ->groupBy('receiving_account_id')
                ->pluck('total', 'receiving_account_id')
                ->map(fn($total) => Money::of($total))
                ->all();
        };

        $in = $sum($this->sales($storeId), 'paid_amount', 'created_at');
        foreach ($sum($this->repayments($storeId), 'amount', 'paid_at') as $id => $total) {
            $in[$id] = Money::add($in[$id] ?? 0, $total);
        }

        return ['in' => $in, 'out' => $sum($this->supplierPayments($storeId), 'amount', 'created_at')];
    }

    /** Sales paid at the till by transfer, not voided. */
    private function sales(int $storeId): Builder
    {
        return Invoice::query()
            ->where('store_id', $storeId)
            ->where('status', Invoice::STATUS_ACTIVE)
            ->where('source', 'sale')
            ->where('paid_amount', '>', 0);
    }

    /** Debt repayments, not reversed. */
    private function repayments(int $storeId): Builder
    {
        return Payment::query()
            ->whereHas('debt', fn(Builder $q) => $q->where('store_id', $storeId))
            ->where('is_reversed', false);
    }

    /** Payments to suppliers, not voided. */
    private function supplierPayments(int $storeId): Builder
    {
        return SupplierPayment::query()->where('store_id', $storeId)->notVoided();
    }
}
