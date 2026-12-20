<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * An extra barcode of a store's product (another flavour or colour sold as the same product).
 * Unique per store together with products.barcode; see App\Rules\BarcodeAvailable.
 */
class ProductBarcode extends Model
{
    protected $fillable = [
        'store_id',
        'product_id',
        // Set when the shared catalog gave this barcode (a flavour of the product's catalog group);
        // null when the shop added it. Ungrouping in the catalog takes back only the first kind.
        'catalog_product_id',
        'barcode',
    ];

    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }
}
