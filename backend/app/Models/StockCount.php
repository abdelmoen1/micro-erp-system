<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A full shop count. `catch_up`: the store is back after a time without the app (goods received,
 * the count, the debts notebook, then the gap's sales); `routine`: just the count.
 */
class StockCount extends Model
{
    use BelongsToStore;

    public const KIND_CATCH_UP = 'catch_up';
    public const KIND_ROUTINE = 'routine';
    public const KINDS = [self::KIND_CATCH_UP, self::KIND_ROUTINE];

    public const STATUS_OPEN = 'open';
    public const STATUS_CLOSED = 'closed';

    /** The shortage is booked as one sale for the gap. */
    public const SETTLE_SALES = 'sales';
    /** The shortage stays a loss (the count's adjustments only). */
    public const SETTLE_LOSS = 'loss';
    public const SETTLEMENTS = [self::SETTLE_SALES, self::SETTLE_LOSS];

    protected $fillable = [
        'store_id', 'kind', 'status', 'gap_since', 'goods_done_at', 'debts_done_at', 'settlement',
        'sales_date', 'invoice_id', 'shortage_value', 'shortage_cost', 'overage_value', 'sold_value',
        'created_by', 'closed_by', 'closed_at',
    ];

    protected function casts(): array
    {
        return [
            'gap_since' => 'date:Y-m-d',
            'sales_date' => 'date:Y-m-d',
            'goods_done_at' => 'datetime',
            'debts_done_at' => 'datetime',
            'closed_at' => 'datetime',
            'shortage_value' => 'decimal:2',
            'shortage_cost' => 'decimal:2',
            'overage_value' => 'decimal:2',
            'sold_value' => 'decimal:2',
        ];
    }

    public function isOpen(): bool
    {
        return $this->status === self::STATUS_OPEN;
    }

    public function lines(): HasMany
    {
        return $this->hasMany(StockCountLine::class);
    }

    public function invoice(): BelongsTo
    {
        return $this->belongsTo(Invoice::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
