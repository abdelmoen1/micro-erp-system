<?php

namespace App\Models;

use App\Traits\BelongsToStore;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * US-0401. Never hard-deleted (BR-04): products are deactivated instead.
 * `current_stock` only changes together with a stock movement.
 * This is the store's own row (name, price, cost, stock). A barcoded item also links to the shared
 * CatalogProduct, which no store edit changes.
 */
class Product extends Model
{
    use BelongsToStore;

    public const STATUS_ACTIVE = 'active';

    public const STATUS_INACTIVE = 'inactive';

    /** What a product card in the app shows besides the row: its flavours and its catalog photo. */
    public const CARD = ['barcodes', 'catalogProduct:id,flavour_of_id,image_updated_at', 'catalogProduct.flavourOf:id,image_updated_at'];

    protected $fillable = [
        'store_id',
        'catalog_product_id',
        'name',
        'barcode',
        'unit',
        'selling_price',
        'cost_price',
        'pack_size',
        'pack_price',
        'case_size',
        'current_stock',
        'minimum_stock',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'selling_price' => 'decimal:2',
            'cost_price' => 'decimal:2',
            'pack_size' => 'integer',
            'pack_price' => 'decimal:2',
            'case_size' => 'integer',
            // CR-13: DECIMAL(12,3); whole numbers for pieces (doc 15 §4).
            'current_stock' => 'decimal:3',
            'minimum_stock' => 'decimal:3',
        ];
    }

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class);
    }

    /** The shared catalog identity, when the barcode is a global GTIN (null for store-only codes). */
    public function catalogProduct(): BelongsTo
    {
        return $this->belongsTo(CatalogProduct::class);
    }

    public function movements(): HasMany
    {
        return $this->hasMany(StockMovement::class);
    }

    /** Extra barcodes: other flavours or colours sold as this same product. */
    public function barcodes(): HasMany
    {
        return $this->hasMany(ProductBarcode::class)->orderBy('id');
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->where('status', self::STATUS_ACTIVE);
    }

    /**
     * The product whose own barcode or one of whose extra barcodes is [code] (already normalized).
     * Callers narrow to a store; extra barcodes only ever point at their own store's products.
     */
    public function scopeWhereBarcode(Builder $query, ?string $code): Builder
    {
        return $query->where(fn(Builder $q) => $q->where('products.barcode', $code)
            ->orWhereIn('products.id', ProductBarcode::query()->select('product_id')->where('barcode', $code)));
    }

    /** [scopeWhereBarcode] joined with OR, for "name like … or barcode …" searches. */
    public function scopeOrWhereBarcode(Builder $query, ?string $code): Builder
    {
        return $query->orWhere(fn(Builder $q) => $q->whereBarcode($code));
    }

    public function isActive(): bool
    {
        return $this->status === self::STATUS_ACTIVE;
    }

    /** Sold and received by the carton too (pack_size pieces for pack_price). */
    public function hasPack(): bool
    {
        return $this->pack_size !== null && $this->pack_price !== null;
    }
}
