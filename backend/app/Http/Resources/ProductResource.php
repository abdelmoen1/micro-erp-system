<?php

namespace App\Http\Resources;

use App\Support\Money;
use App\Support\Quantity;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Quantities are strings in the product's unit: "12" pieces, "2.500" kg (doc 15 §4). */
class ProductResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            // Shared catalog item (null for store-only barcodes); name and unit below are this store's.
            'catalog_product_id' => $this->catalog_product_id,
            'name' => $this->name,
            // 2.0: a medicine's active ingredient, and a clothing model's size and colour. All the
            // sizes and colours of one model share group_id (the first row's id).
            'generic_name' => $this->generic_name,
            'size' => $this->size,
            'color' => $this->color,
            // Clothing: the shop's section and season.
            'category' => $this->category,
            'season' => $this->season,
            'group_id' => $this->variant_of ?? ($this->size !== null || $this->color !== null ? $this->id : null),
            'barcode' => $this->barcode,
            // Extra barcodes (other flavours sold as this product); only where the list was loaded.
            'barcodes' => $this->whenLoaded('barcodes', fn() => $this->barcodes->pluck('barcode')->values()),
            // The shared catalog item's photo (set by the platform admin), or null.
            'image_url' => $this->whenLoaded('catalogProduct', fn() => $this->catalogProduct?->imageUrl()),
            'unit' => $this->unit,
            'selling_price' => Money::of($this->selling_price),
            // The price before an end-of-season markdown (تصفية), only while the product is marked down.
            'regular_price' => $this->regular_price === null ? null : Money::of($this->regular_price),
            'cost_price' => $this->cost_price === null ? null : Money::of($this->cost_price),
            // Wholesale carton (piece products only): pack_size pieces for pack_price; stock stays in pieces.
            'pack_size' => $this->pack_size,
            'pack_price' => $this->pack_price === null ? null : Money::of($this->pack_price),
            // The distributor's big case (طرد): case_size cartons. Only for showing stock and receiving.
            'case_size' => $this->case_size,
            'current_stock' => Quantity::format($this->current_stock, $this->unit),
            'minimum_stock' => Quantity::format($this->minimum_stock, $this->unit),
            'is_low_stock' => Quantity::compare($this->current_stock, $this->minimum_stock) <= 0,
            'status' => $this->status,
            // Only on GET /products/{id} for an owner or manager: may it be deleted for good?
            'deletable' => $this->when(array_key_exists('deletable', $this->resource->getAttributes()),fn() => (bool) $this->resource->getAttribute('deletable')),
            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
