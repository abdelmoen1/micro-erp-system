<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Customer extends Model
{
    use BelongsToStore, SoftDeletes;

    // US-0301 AC4: inactive customers are hidden from new sales; history stays payable.
    public const STATUS_ACTIVE = 'active';

    public const STATUS_INACTIVE = 'inactive';

    protected $fillable = [
        'name',
        'phone',
        'address',
        'notes',
        'credit_limit',
        'store_id',
    ];

    /** The public statement link (StatementLinkService) never leaves the server in a model dump. */
    protected $hidden = [
        'statement_token_hash',
        'statement_token',
    ];

    public function isActive(): bool
    {
        return ($this->status ?? self::STATUS_ACTIVE) === self::STATUS_ACTIVE;
    }

    protected function casts(): array
    {
        return [
            // US-0305: NULL = no limit (BR-01, D-26).
            'credit_limit' => 'decimal:2',
            // Kept only so the shop can send the same link again; the lookup uses the hash.
            'statement_token' => 'encrypted',
            'statement_link_issued_at' => 'datetime',
        ];
    }

    public function store()
    {
        return $this->belongsTo(Store::class);
    }

    public function invoices()
    {
        return $this->hasMany(Invoice::class);
    }

    /** Debts by their own customer_id (US-0701), the source of the customer's balance. */
    public function ledgerDebts()
    {
        return $this->hasMany(Debt::class, 'customer_id');
    }

    /** Every payment of the customer, those without a debt being credit they left with the shop. */
    public function payments()
    {
        return $this->hasMany(Payment::class, 'customer_id');
    }

    /** Adds `credit_in` and `credit_used`; CustomerResource turns them into the customer's credit. */
    public function scopeWithCredit($query)
    {
        return $query
            ->withSum(['payments as credit_in' => fn($q) => $q->whereNull('debt_id')->where('is_reversed', false)], 'amount')
            ->withSum(['payments as credit_used' => fn($q) => $q->where('method', Payment::METHOD_CREDIT)->where('is_reversed', false)], 'amount');
    }

    public function debts()
    {
        return $this->hasManyThrough(
            Debt::class,
            Invoice::class,
            'customer_id', // Foreign key on invoices
            'invoice_id',  // Foreign key on debts
            'id',          // Local key on customers
            'id'           // Local key on invoices
        );
    }
}
