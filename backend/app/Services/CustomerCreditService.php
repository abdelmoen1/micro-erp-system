<?php

namespace App\Services;

use App\Models\Customer;
use App\Models\Debt;
use App\Models\Payment;
use App\Models\User;
use App\Support\Money;
use Illuminate\Support\Str;

/**
 * A customer's credit: what they paid beyond their debts and the shop still holds for them.
 *
 * It is never a stored number. Credit taken in is a live payment with no debt; credit used is a live
 * payment of method `credit` on a debt. The credit is the first less the second, so a reversal or a
 * void puts it right by itself. Callers hold the customer row locked ({@see lockCustomer}) while they
 * read and use it, so two phones can never spend the same credit.
 */
class CustomerCreditService
{
    public function __construct(private readonly DebtLedger $ledger) {}

    public function balance(int $storeId, int $customerId): string
    {
        $live = fn() => Payment::query()
            ->where('store_id', $storeId)
            ->where('customer_id', $customerId)
            ->where('is_reversed', false);

        return Money::maxZero(Money::sub(
            Money::sum($live()->whereNull('debt_id')->pluck('amount')),
            Money::sum($live()->where('method', Payment::METHOD_CREDIT)->pluck('amount')),
        ));
    }

    /** Serialises every credit change of one customer (taking, using, reversing). */
    public function lockCustomer(int $storeId, int $customerId): void
    {
        Customer::query()->where('store_id', $storeId)->whereKey($customerId)->lockForUpdate()->first();
    }

    /**
     * Pays the customer's open debts from their credit, oldest due first, as one group of `credit`
     * payments. Called whenever a debt is added or reopened. Returns what was used.
     */
    public function apply(?User $actor, int $storeId, int $customerId): string
    {
        $this->lockCustomer($storeId, $customerId);
        $left = $this->balance($storeId, $customerId);

        if (!Money::isPositive($left)) {
            return '0.00';
        }

        $debts = Debt::query()
            ->where('store_id', $storeId)
            ->where('customer_id', $customerId)
            ->where('status', '<>', Debt::STATUS_CANCELLED)
            ->where('remaining_amount', '>', 0)
            ->orderByRaw('CASE WHEN due_date IS NULL THEN 1 ELSE 0 END')
            ->orderBy('due_date')
            ->orderBy('id')
            ->lockForUpdate()
            ->get();

        $groupId = (string) Str::uuid();
        $used = '0.00';

        foreach ($debts as $debt) {
            if (!Money::isPositive($left)) {
                break;
            }
            $share = Money::compare($left, $debt->remaining_amount) < 0 ? $left : Money::of($debt->remaining_amount);
            $debt->payments()->create([
                'store_id' => $storeId,
                'customer_id' => $customerId,
                'amount' => $share,
                'method' => Payment::METHOD_CREDIT,
                'paid_at' => now(),
                'notes' => 'من رصيد الزبون',
                'created_by' => $actor?->id,
                'payment_group_id' => $groupId,
            ]);
            $this->ledger->recalculate($debt);
            $used = Money::add($used, $share);
            $left = Money::sub($left, $share);
        }

        return $used;
    }

    /**
     * Gives back to the customer's credit what was paid from it on [debt] (its sale is voided, or
     * an old debt is changed or deleted). Returns what came back.
     */
    public function release(?User $actor, Debt $debt, string $reason): string
    {
        $this->lockCustomer($debt->store_id, $debt->customer_id);

        $used = $debt->payments()
            ->where('method', Payment::METHOD_CREDIT)
            ->where('is_reversed', false)
            ->lockForUpdate()
            ->get();

        foreach ($used as $payment) {
            $payment->update([
                'is_reversed' => true,
                'reversed_at' => now(),
                'reversed_by' => $actor?->id,
                'reversal_reason' => $reason,
            ]);
        }

        if ($used->isNotEmpty()) {
            $this->ledger->recalculate($debt);
        }

        return Money::sum($used->pluck('amount'));
    }
}
