<?php

namespace App\Services;

use App\Models\CatalogProduct;
use App\Models\Product;
use App\Models\ProductBarcode;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Flavours in the shared catalog. The platform admin groups the flavours or colours of one item
 * (Pringles onion and paprika, Zahiman dark and classic) under a main catalog item; then every shop
 * sells the whole group as one product: the group's barcodes are given to the shop's product as
 * extra barcodes (`product_barcodes.catalog_product_id` = the main item), so scanning any flavour
 * finds it, at the till and offline alike.
 *
 * A shop's own data is never merged: a shop that already sells a flavour as a separate product
 * keeps it, and a barcode a shop already uses is never taken over. Ungrouping takes back only the
 * barcodes the catalog gave.
 */
class CatalogFlavourService
{
    /** Enough flavours for any item; more is a sign two items got mixed. */
    public const MAX_FLAVOURS = 50;

    public function __construct(private readonly AuditService $audit) {}

    /**
     * Puts [barcode] under [main] (a flavour passed as [main] stands for its group). A catalog item
     * already on that barcode joins with the flavours under it; a barcode no shop has saved yet gets
     * a catalog row named like the group. Returns the flavour row and how many shop products got
     * new barcodes.
     *
     * @return array{flavour: CatalogProduct, products_updated: int}
     */
    public function add(CatalogProduct $main, string $barcode, User $actor): array
    {
        $result = DB::transaction(function () use ($main, $barcode, $actor) {
            $main = CatalogProduct::query()->lockForUpdate()->findOrFail($main->flavour_of_id ?? $main->id);
            $item = CatalogProduct::query()->where('barcode', $barcode)->lockForUpdate()->first();

            if ($item?->id === $main->id) {
                throw ValidationException::withMessages(['barcode' => ['هذا باركود المنتج نفسه.']]);
            }
            if ($item !== null && $item->flavour_of_id === $main->id) {
                throw ValidationException::withMessages(['barcode' => ['هذا الطعم موجود بالمجموعة.']]);
            }
            if ($item !== null && $item->flavour_of_id !== null) {
                $other = $item->flavourOf;
                throw ValidationException::withMessages(['barcode' => ['هذا الباركود طعم من «' . $other->name . '». افصله من هناك أولاً.']]);
            }

            $joining = $item === null ? 1 : 1 + $item->flavours()->count();
            if ($main->flavours()->count() + $joining > self::MAX_FLAVOURS) {
                throw ValidationException::withMessages(['barcode' => ['هذه المجموعة فيها أطعم كثيرة.']]);
            }

            if ($item === null) {
                $item = CatalogProduct::create([
                    'barcode' => $barcode,
                    'name' => $main->name,
                    'unit' => $main->unit,
                    'flavour_of_id' => $main->id,
                    'created_by' => $actor->id,
                ]);
            } else {
                // A main item joins with its flavours; what its own group gave the shops is taken back
                // and given again below as part of the bigger group.
                $this->takeBack(ProductBarcode::query()->where('catalog_product_id', $item->id));
                CatalogProduct::query()->where('flavour_of_id', $item->id)->update(['flavour_of_id' => $main->id]);
                $item->update(['flavour_of_id' => $main->id]);
            }

            return ['flavour' => $item, 'products_updated' => $this->spread($main)];
        });

        $this->audit->record('platform.catalog_flavour_added', $main, [
            'barcode' => $barcode,
            'flavour_id' => $result['flavour']->id,
            'products_updated' => $result['products_updated'],
        ], $actor);

        return $result;
    }

    /**
     * Takes [flavour] out of [main]'s group: it becomes a lone catalog item again, and the shops
     * lose only the barcodes the group gave them (the flavour's barcode on the group's products, the
     * group's barcodes on the flavour's products). Returns how many shop products changed.
     */
    public function remove(CatalogProduct $main, CatalogProduct $flavour, User $actor): int
    {
        abort_unless($flavour->flavour_of_id === $main->id, 404);

        $changed = DB::transaction(function () use ($main, $flavour) {
            $flavour->update(['flavour_of_id' => null]);

            return $this->takeBack(ProductBarcode::query()->where('catalog_product_id', $main->id)
                ->where(fn($q) => $q->where('barcode', $flavour->barcode)
                    ->orWhereIn('product_id', Product::query()->select('id')->where('catalog_product_id', $flavour->id))));
        });

        $this->audit->record('platform.catalog_flavour_removed', $main, [
            'barcode' => $flavour->barcode,
            'flavour_id' => $flavour->id,
            'products_updated' => $changed,
        ], $actor);

        return $changed;
    }

    /**
     * Gives a product that was just linked to the catalog the rest of its group's barcodes. Called by
     * ProductService inside its transaction; a product outside any group is left alone.
     */
    public function fill(Product $product): void
    {
        $item = $product->catalog_product_id === null ? null : CatalogProduct::query()->find($product->catalog_product_id);
        if ($item === null) {
            return;
        }
        $mainId = $item->flavour_of_id ?? $item->id;
        $codes = $this->groupBarcodes($mainId);
        if (count($codes) > 1) {
            $this->give($product, $codes, $mainId);
        }
    }

    /**
     * The item a shop links a new product with [item]'s barcode to: the group's main item, unless the
     * shop already sells the group as another product (one shop product per catalog item); then the
     * flavour itself, or nothing when that is taken too.
     */
    public function sellAs(CatalogProduct $item, int $storeId, ?int $productId = null): ?CatalogProduct
    {
        $free = fn(int $catalogId) => !Product::query()->where('store_id', $storeId)
            ->where('catalog_product_id', $catalogId)
            ->when($productId, fn($q) => $q->whereKeyNot($productId))
            ->exists();

        if ($item->flavour_of_id !== null && $free($item->flavour_of_id)) {
            return $item->main();
        }

        return $free($item->id) ? $item : null;
    }

    /** Every shop product linked to the group gets the group's barcodes it does not use yet. */
    private function spread(CatalogProduct $main): int
    {
        $codes = $this->groupBarcodes($main->id);
        $updated = 0;
        Product::query()
            ->whereIn('catalog_product_id', CatalogProduct::query()->select('id')
                ->where(fn($q) => $q->whereKey($main->id)->orWhere('flavour_of_id', $main->id)))
            ->orderBy('id')
            ->each(function (Product $product) use ($codes, $main, &$updated) {
                if ($this->give($product, $codes, $main->id) > 0) {
                    $updated++;
                }
            });

        return $updated;
    }

    /** @return list<string> the main item's barcode and its flavours' */
    private function groupBarcodes(int $mainId): array
    {
        return CatalogProduct::query()
            ->where(fn($q) => $q->whereKey($mainId)->orWhere('flavour_of_id', $mainId))
            ->orderBy('id')
            ->pluck('barcode')
            ->all();
    }

    /** Adds the [codes] free in the product's shop as extra barcodes; returns how many. */
    private function give(Product $product, array $codes, int $mainId): int
    {
        $codes = array_values(array_diff($codes, [$product->barcode]));
        if ($codes === []) {
            return 0;
        }
        $taken = Product::query()->where('store_id', $product->store_id)->whereIn('barcode', $codes)->pluck('barcode')
            ->merge(ProductBarcode::query()->where('store_id', $product->store_id)->whereIn('barcode', $codes)->pluck('barcode'))
            ->all();
        $free = array_values(array_diff($codes, $taken));
        if ($free === []) {
            return 0;
        }

        $now = now();
        $added = ProductBarcode::query()->insertOrIgnore(array_map(fn(string $code) => [
            'store_id' => $product->store_id,
            'product_id' => $product->id,
            'catalog_product_id' => $mainId,
            'barcode' => $code,
            'created_at' => $now,
            'updated_at' => $now,
        ], $free));
        if ($added > 0) {
            $product->touch();
        }

        return $added;
    }

    /** Deletes catalog-given barcodes and touches their products so phones sync; returns products changed. */
    private function takeBack($query): int
    {
        $rows = $query->get(['id', 'product_id']);
        if ($rows->isEmpty()) {
            return 0;
        }
        ProductBarcode::query()->whereKey($rows->pluck('id'))->delete();
        $productIds = $rows->pluck('product_id')->unique();
        Product::query()->whereKey($productIds)->update(['updated_at' => now()]);

        return $productIds->count();
    }
}
