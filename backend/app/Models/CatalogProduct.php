<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * The platform-wide identity of a barcoded item, shared by every store (no store_id, no prices,
 * no stock). A store sells it through its own `products` row (price, cost, stock, its own name).
 * Written once by the store that first saves the barcode; store edits never change it. The
 * platform admin may correct its name and give it a photo (Admin\CatalogEditController).
 */
class CatalogProduct extends Model
{
    protected $fillable = [
        'barcode',
        'name',
        'unit',
        'created_by_store_id',
        'created_by',
        'image_updated_at',
    ];

    protected function casts(): array
    {
        return [
            'image_updated_at' => 'datetime',
        ];
    }

    public function products(): HasMany
    {
        return $this->hasMany(Product::class);
    }

    public function image(): HasOne
    {
        return $this->hasOne(CatalogImage::class);
    }

    /**
     * Public URL of the photo, versioned by its time so a phone keeps it until it changes; null
     * without a photo.
     */
    public function imageUrl(): ?string
    {
        return $this->image_updated_at === null
            ? null
            : route('catalog-images.show', ['catalogProduct' => $this->id, 'v' => $this->image_updated_at->getTimestamp()]);
    }
}
