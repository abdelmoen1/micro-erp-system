<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Goods of one product that arrived with one expiry date (pharmacies and other shops that track
 * expiry). `quantity` is what came in; what is left is worked out by App\Services\ExpiryService.
 */
class ProductBatch extends Model
{
    use BelongsToStore;

    protected $fillable = [
        'store_id',
        'product_id',
        'expiry_date',
        'quantity',
        'purchase_invoice_id',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'expiry_date' => 'date',
            'quantity' => 'decimal:3',
        ];
    }

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }
}
