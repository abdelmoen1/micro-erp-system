<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One counted product of a [StockCount]: the stock before, what was on the shelf, the correction. */
class StockCountLine extends Model
{
    public const TREATMENT_SOLD = 'sold';
    public const TREATMENT_LOSS = 'loss';

    protected $fillable = ['stock_count_id', 'product_id', 'stock_before', 'counted', 'difference', 'treatment', 'counted_by'];

    protected function casts(): array
    {
        return [
            'stock_before' => 'decimal:3',
            'counted' => 'decimal:3',
            'difference' => 'decimal:3',
        ];
    }

    public function stockCount(): BelongsTo
    {
        return $this->belongsTo(StockCount::class);
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }
}
