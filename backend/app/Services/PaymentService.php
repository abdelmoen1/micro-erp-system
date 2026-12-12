<?php

namespace App\Services;

use App\Exceptions\ApiException;
use App\Models\Customer;
use App\Models\Debt;
use App\Models\Payment;
use App\Models\ReceivingAccount;
use App\Models\User;
use App\Support\Money;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * US-0703 payments v1 (D-10, D-11, DEF-10). Every payment names its store, customer and creator;
 * a debt's balance is always re-derived from facts by DebtLedger. A payment recorded as part of a
 * group (pay-all) can only be reversed with its whole group.
 */
class PaymentService
{
    public function __construct(
        private readonly DebtLedger $ledger,
        private readonly AuditService $audit,
        private readonly CustomerCreditService $credits,
    ) {}

    /** One payment on one debt. */
    public function payDebt(User $actor, int $debtId, string $amount, string $method, ?string $paidAt = null, ?string $notes = null): Payment
    {
        return DB::transaction(function () use ($actor, $debtId, $amount, $method, $paidAt, $notes) {
            $debt = Debt::query()
                ->whereKey($debtId)
                ->where('store_id', $actor->store_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($debt->status === Debt::STATUS_CANCELLED || Money::isZero($debt->remaining_amount)) {
                throw ApiException::businessRule('DEBT_ALREADY_PAID', 'هذا الدين مسدد بالكامل.', [
                    'debt_id' => ['هذا الدين مسدد بالكامل.'],
                ]);
            }

            if (Money::compare($amount, $debt->remaining_amount) > 0) {
                $message = 'مبلغ الدفعة أكبر من المبلغ المتبقي: ' . Money::of($debt->remaining_amount);
                throw ApiException::businessRule('PAYMENT_EXCEEDS_REMAINING', $message, ['amount' => [$message]]);
            }

            $payment = $this->record($actor, $debt, $amount, $method, $paidAt, $notes);
            $this->ledger->recalculate($debt);

            return $payment;
        });
    }

    /**
     * US-0705 AC2 / UC-13: a customer pays at the counter. Without an amount the whole remaining
     * balance is settled (pay-all); with one, it is allocated to open debts oldest due date first
     * (debts without a due date last), the last one partially. One group id ties the payments.
     *
     * An amount above what is owed is accepted: the extra is one more payment of the group with no
     * debt, and the shop keeps it as the customer's credit for their next debt. A customer who owes
     * nothing may leave money the same way. [maxCredit] caps that extra (null = no cap): a payment
     * queued offline brings what the cashier meant to leave, and more than that means the balance
     * changed meanwhile (another phone collected), so it is refused for review.
     *
     * @return array{payment_group_id: string, debts_count: int, total_paid: string, remaining_after: string, credit_added: string, credit_after: string}
     */
    public function payCustomer(
        User $actor,
        Customer $customer,
        ?string $amount,
        string $method,
        ?string $paidAt = null,
        ?string $notes = null,
        ?int $receivingAccountId = null,
        ?string $maxCredit = null,
    ): array {
        $account = ReceivingAccount::forTransfer($actor->store_id, $method, $receivingAccountId);

        return DB::transaction(function () use ($actor, $customer, $amount, $method, $paidAt, $notes, $account, $maxCredit) {
            $this->credits->lockCustomer($actor->store_id, $customer->id);
            $debts = $this->openDebts($actor->store_id, $customer->id);

            if ($debts->isEmpty() && $amount === null) {
                throw ApiException::businessRule('NOTHING_TO_PAY', 'لا يوجد على هذا العميل أي مبلغ متبقي.', [
                    'customer' => ['لا يوجد على هذا العميل أي مبلغ متبقي.'],
                ]);
            }

            $owed = Money::sum($debts->pluck('remaining_amount'));
            $left = $amount === null ? $owed : Money::of($amount);

            if ($maxCredit !== null && Money::compare(Money::sub($left, $owed), Money::of($maxCredit)) > 0) {
                if ($debts->isEmpty() && Money::isZero($maxCredit)) {
                    throw ApiException::businessRule('NOTHING_TO_PAY', 'لا يوجد على هذا العميل أي مبلغ متبقي.', [
                        'customer' => ['لا يوجد على هذا العميل أي مبلغ متبقي.'],
                    ]);
                }
                $message = 'مبلغ الدفعة أكبر من المبلغ المتبقي: ' . $owed;
                throw ApiException::businessRule('PAYMENT_EXCEEDS_REMAINING', $message, ['amount' => [$message]]);
            }

            $groupId = (string) Str::uuid();
            $paid = '0.00';
            $count = 0;

            foreach ($debts as $debt) {
                if (!Money::isPositive($left)) {
                    break;
                }
                $share = Money::compare($left, $debt->remaining_amount) < 0 ? $left : Money::of($debt->remaining_amount);
                $this->record($actor, $debt, $share, $method, $paidAt, $notes, $groupId, $account);
                $this->ledger->recalculate($debt);
                $paid = Money::add($paid, $share);
                $left = Money::sub($left, $share);
                $count++;
            }

            // What is left after every debt is paid stays with the shop as the customer's credit.
            $creditAdded = Money::maxZero($left);
            if (Money::isPositive($creditAdded)) {
                $this->record($actor, null, $creditAdded, $method, $paidAt, $notes, $groupId, $account, $customer);
                $this->audit->record('customer.credit_added', $customer, [
                    'amount' => $creditAdded,
                    'payment_group_id' => $groupId,
                    'method' => $method,
                ], $actor);
            }

            return [
                'payment_group_id' => $groupId,
                'debts_count' => $count,
                'total_paid' => Money::add($paid, $creditAdded),
                'remaining_after' => Money::sub($owed, $paid),
                'credit_added' => $creditAdded,
                'credit_after' => $this->credits->balance($actor->store_id, $customer->id),
            ];
        });
    }

    /** D-11: a single payment of a group is never reversed alone (DEF-10). */
    public function reverse(User $actor, Payment $payment, string $reason): Payment
    {
        return DB::transaction(function () use ($actor, $payment, $reason) {
            $locked = Payment::query()->whereKey($payment->id)->lockForUpdate()->firstOrFail();

            if ($locked->payment_group_id !== null
                && Payment::query()->where('payment_group_id', $locked->payment_group_id)->count() > 1) {
                throw ApiException::businessRule(
                    'REVERSE_GROUP_REQUIRED',
                    'هذه الدفعة جزء من عملية سداد جماعية؛ اعكس العملية كاملة.',
                    ['payment' => ['هذه الدفعة جزء من عملية سداد جماعية؛ اعكس العملية كاملة.']],
                    ['payment_group_id' => $locked->payment_group_id],
                );
            }

            if ($locked->is_reversed) {
                throw ApiException::businessRule('PAYMENT_ALREADY_REVERSED', 'هذه الدفعة ملغاة بالفعل.', [
                    'payment' => ['هذه الدفعة ملغاة بالفعل.'],
                ]);
            }

            $this->guardCredit(collect([$locked]));

            $debt = $locked->debt_id === null ? null : Debt::query()->whereKey($locked->debt_id)->lockForUpdate()->firstOrFail();
            $this->markReversed($actor, $locked, $reason);
            if ($debt) {
                $this->ledger->recalculate($debt);
            }

            $this->audit->record('payment.reversed', $locked, [
                'amount' => Money::of($locked->amount),
                'debt_id' => $debt?->id,
                'customer_id' => $locked->customer_id,
                'reason' => $reason,
            ], $actor);

            // A reopened debt is paid again from any credit the customer still has.
            $this->credits->apply($actor, $locked->store_id, $locked->customer_id);

            return $locked;
        });
    }

    /** @return array{payment_group_id: string, debts_count: int, total_reversed: string} */
    public function reverseGroup(User $actor, string $groupId, string $reason): array
    {
        return DB::transaction(function () use ($actor, $groupId, $reason) {
            $group = Payment::query()
                ->where('payment_group_id', $groupId)
                ->where('store_id', $actor->store_id)
                ->lockForUpdate()
                ->get();

            // Unknown or another store's group: never reveal existence.
            abort_if($group->isEmpty(), 404);

            $live = $group->where('is_reversed', false);

            if ($live->isEmpty()) {
                throw ApiException::businessRule('PAYMENT_ALREADY_REVERSED', 'تم إلغاء عملية السداد هذه بالفعل.', [
                    'payment_group_id' => ['تم إلغاء عملية السداد هذه بالفعل.'],
                ]);
            }

            $this->guardCredit($live);

            $debts = Debt::query()
                ->whereIn('id', $live->pluck('debt_id')->filter())
                ->where('store_id', $actor->store_id)
                ->orderBy('id')
                ->lockForUpdate()
                ->get();

            foreach ($live as $payment) {
                $this->markReversed($actor, $payment, $reason);
            }

            foreach ($debts as $debt) {
                $this->ledger->recalculate($debt);
            }

            $total = Money::sum($live->pluck('amount'));

            $this->audit->record('payment_group.reversed', 'PaymentGroup', [
                'entity_id' => $groupId,
                'payments_count' => $live->count(),
                'total_reversed' => $total,
                'reason' => $reason,
            ], $actor);

            $this->credits->apply($actor, $actor->store_id, (int) $live->first()->customer_id);

            return [
                'payment_group_id' => $groupId,
                'debts_count' => $debts->count(),
                'total_reversed' => $total,
            ];
        });
    }

    /**
     * A payment from the customer's credit is not undone by hand: it goes back to the credit when
     * its sale is voided. Credit taken in can be reversed only while the customer still has it.
     *
     * @param  Collection<int, Payment>  $live
     */
    private function guardCredit(Collection $live): void
    {
        if ($live->contains(fn(Payment $p) => $p->method === Payment::METHOD_CREDIT)) {
            $message = 'هذا سداد من رصيد الزبون، ويرجع للرصيد وحده إذا أُلغيت الفاتورة.';
            throw ApiException::businessRule('CREDIT_PAYMENT_NOT_REVERSIBLE', $message, ['payment' => [$message]]);
        }

        $taken = Money::sum($live->filter(fn(Payment $p) => $p->isCreditTaken())->pluck('amount'));
        if (!Money::isPositive($taken)) {
            return;
        }

        $first = $live->first();
        $this->credits->lockCustomer($first->store_id, $first->customer_id);
        $credit = $this->credits->balance($first->store_id, $first->customer_id);

        if (Money::compare($taken, $credit) > 0) {
            $message = 'لا يمكن إلغاء هذه الدفعة: الزائد منها صار رصيدًا للزبون واستُخدم في دين لاحق. ألغِ ذلك البيع أولًا.';
            throw ApiException::businessRule('CREDIT_ALREADY_USED', $message, ['payment' => [$message]], [
                'credit_taken' => $taken,
                'credit_left' => $credit,
            ]);
        }
    }

    /** @return Collection<int, Debt> open debts of the customer, locked, oldest due first */
    private function openDebts(int $storeId, int $customerId): Collection
    {
        return Debt::query()
            ->where('store_id', $storeId)
            ->where('customer_id', $customerId)
            ->where('status', '<>', Debt::STATUS_CANCELLED)
            ->where('remaining_amount', '>', 0)
            ->orderByRaw('CASE WHEN due_date IS NULL THEN 1 ELSE 0 END')
            ->orderBy('due_date')
            ->orderBy('id')
            ->lockForUpdate()
            ->get();
    }

    /** A payment on [debt]; with no debt, credit taken from [customer]. */
    private function record(
        User $actor,
        ?Debt $debt,
        string $amount,
        string $method,
        ?string $paidAt,
        ?string $notes,
        ?string $groupId = null,
        ?ReceivingAccount $account = null,
        ?Customer $customer = null,
    ): Payment {
        return Payment::create([
            'debt_id' => $debt?->id,
            // The transfer account the money arrived on, as named then (like a transfer sale).
            'receiving_account_id' => $account?->id,
            'account_snapshot_name' => $account?->account_name,
            'account_snapshot_identifier' => $account?->account_identifier,
            'store_id' => $debt->store_id ?? $actor->store_id,
            'customer_id' => $debt->customer_id ?? $customer?->id,
            'amount' => Money::of($amount),
            'method' => $method,
            'paid_at' => $paidAt ?? now(),
            'notes' => $notes,
            'created_by' => $actor->id,
            'payment_group_id' => $groupId,
        ]);
    }

    private function markReversed(User $actor, Payment $payment, string $reason): void
    {
        $payment->update([
            'is_reversed' => true,
            'reversed_at' => now(),
            'reversed_by' => $actor->id,
            'reversal_reason' => $reason,
        ]);
    }
}
