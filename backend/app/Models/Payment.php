<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Money a customer paid, on one debt; or, with no debt, the part paid beyond what they owed, kept
 * as their credit. A payment made from that credit (method `credit`) moved no money: it only moves
 * the credit onto a debt, so money-in totals leave it out ({@see scopeMoneyIn}).
 */
class Payment extends Model
{
    use BelongsToStore;

    /** Paid from the customer's credit, not money taken in. */
    public const METHOD_CREDIT = 'credit';

    protected $fillable = [
        'store_id',
        'debt_id',
        'customer_id',
        'amount',
        'notes',
        'method',
        'receiving_account_id',
        'account_snapshot_name',
        'account_snapshot_identifier',
        'paid_at',
        'payment_group_id',
        'created_by',
        'is_reversed',
        'reversed_at',
        'reversed_by',
        'reversal_reason',
        'synced_at',
    ];
    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'is_reversed' => 'boolean',
            'paid_at' => 'datetime',
            'reversed_at' => 'datetime',
            'synced_at' => 'datetime',
        ];
    }

    /** US-0703: a payment always carries its debt's store and customer, whichever path writes it. */
    protected static function booted(): void
    {
        static::creating(function (Payment $payment) {
            if ($payment->store_id === null || $payment->customer_id === null) {
                $debt = $payment->debt ?? Debt::query()->find($payment->debt_id);
                $payment->store_id ??= $debt?->store_id;
                $payment->customer_id ??= $debt?->customer_id;
            }
        });
    }

    /** Money that came in (repayments and credit taken), not reversed: what the tills and accounts count. */
    public function scopeMoneyIn(Builder $query): Builder
    {
        return $query->where($this->getTable() . '.is_reversed', false)
            ->where($this->getTable() . '.method', '<>', self::METHOD_CREDIT);
    }

    /** The extra paid beyond the debts: no debt, kept as the customer's credit. */
    public function isCreditTaken(): bool
    {
        return $this->debt_id === null;
    }

    public function debt()
    {
        return $this->belongsTo(Debt::class);
    }

    public function customer()
    {
        return $this->belongsTo(Customer::class);
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function reverser()
    {
        return $this->belongsTo(User::class, 'reversed_by');
    }
}
