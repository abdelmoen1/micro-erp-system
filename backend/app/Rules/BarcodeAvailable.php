<?php

namespace App\Rules;

use App\Models\Product;
use App\Models\ProductBarcode;
use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * A barcode is used once per store: as a product's own barcode or as an extra one (another flavour
 * of a product). The message names the product that has it, so the shop knows where to look.
 * [products] = false checks only the extra barcodes (the product forms keep their unique rule).
 */
final class BarcodeAvailable implements ValidationRule
{
    public function __construct(
        private readonly int $storeId,
        private readonly ?int $ignoreProductId = null,
        private readonly bool $products = true,
    ) {
    }

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!is_string($value) || $value === '') {
            return;
        }

        $extra = ProductBarcode::query()
            ->where('store_id', $this->storeId)
            ->where('barcode', $value)
            ->when($this->ignoreProductId, fn($q, int $id) => $q->where('product_id', '<>', $id))
            ->with('product:id,name')
            ->first();
        if ($extra) {
            $fail(self::message($extra->product?->name));

            return;
        }

        if ($this->products) {
            $owner = Product::query()
                ->forStore($this->storeId)
                ->where('barcode', $value)
                ->when($this->ignoreProductId, fn($q, int $id) => $q->where('id', '<>', $id))
                ->first(['id', 'name']);
            if ($owner) {
                $fail(self::message($owner->name));
            }
        }
    }

    public static function message(?string $productName): string
    {
        return $productName === null
            ? 'الباركود مستخدم لصنف آخر في متجرك.'
            : "الباركود مستخدم للصنف «{$productName}» في متجرك.";
    }
}
