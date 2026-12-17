<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * The platform-wide identity of a barcoded item, shared by every store (no store_id, no prices,
 * no stock). A store sells it through its own `products` row (price, cost, stock, its own name).
 * Written once by the store that first saves the barcode; store edits never change it. The
 * platform admin may correct its name and give it a photo (Admin\CatalogEditController), and put
 * flavours of one item under its main row (`flavour_of_id`, see App\Services\CatalogFlavourService).
 */
class CatalogProduct extends Model
{
    protected $fillable = [
        'barcode',
        'name',
        'unit',
        'flavour_of_id',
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

    /** The group's main item when this row is one of its flavours; null for a main or lone item. */
    public function flavourOf(): BelongsTo
    {
        return $this->belongsTo(self::class, 'flavour_of_id');
    }

    /** The flavours grouped under this main item. */
    public function flavours(): HasMany
    {
        return $this->hasMany(self::class, 'flavour_of_id')->orderBy('id');
    }

    /** The item a shop sells this barcode as: the group's main item, or this row when it is not a flavour. */
    public function main(): self
    {
        return $this->flavour_of_id === null ? $this : ($this->flavourOf ?? $this);
    }

    /** Main items and lone items, without the flavours under them. */
    public function scopeMains(Builder $query): Builder
    {
        return $query->whereNull('flavour_of_id');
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
        if ($this->image_updated_at === null) {
            // A flavour without its own photo shows the group's.
            return $this->flavour_of_id !== null && $this->relationLoaded('flavourOf') ? $this->flavourOf?->imageUrl() : null;
        }

        return route('catalog-images.show', ['catalogProduct' => $this->id, 'v' => $this->image_updated_at->getTimestamp()]);
    }
}
