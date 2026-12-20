<?php

namespace App\Services;

use App\Exceptions\ApiException;
use App\Models\Product;
use App\Models\ProductBarcode;
use App\Models\User;
use App\Support\Barcode;
use App\Support\Quantity;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Sizes and colours of one clothing model (2.0). Every size+colour is its own product row with its
 * own barcode, price and stock, so the till, stock, counts and the phone's offline copy need no
 * change. Rows of one model point at the model's first row (variant_of); its name is the model's
 * name followed by the size and the colour ("قميص كتان M أزرق").
 */
class ProductVariantService
{
    /** Enough for every size × colour of a model. */
    public const MAX_PER_MODEL = 120;

    public function __construct(private readonly ProductService $products, private readonly AuditService $audit) {}

    /** The model's rows, first row first. */
    public function group(Product $product): Collection
    {
        $rootId = $product->groupId();

        return Product::query()
            ->forStore($product->store_id)
            ->where(fn($q) => $q->whereKey($rootId)->orWhere('variant_of', $rootId))
            ->with('barcodes')
            ->orderBy('id')
            ->get();
    }

    /**
     * Adds every missing size × colour to [product]'s model. A product that is not yet part of a
     * model becomes the first size+colour itself (its stock stays with it). New rows copy the
     * model's prices and start with no stock: the goods are counted in when they arrive.
     *
     * @param list<string> $sizes
     * @param list<string> $colors
     */
    public function add(User $actor, Product $product, array $sizes, array $colors): Collection
    {
        if ($product->unit !== Quantity::UNIT_PIECE) {
            throw ApiException::conflict('VARIANTS_PIECES_ONLY', 'المقاسات والألوان للأصناف التي تُباع بالقطعة فقط.');
        }

        $sizes = $this->clean($sizes, 16);
        $colors = $this->clean($colors, 32);
        if ($sizes === [] && $colors === []) {
            throw \Illuminate\Validation\ValidationException::withMessages(['sizes' => ['اختر مقاسًا أو لونًا واحدًا على الأقل.']]);
        }

        return DB::transaction(function () use ($actor, $product, $sizes, $colors) {
            $root = Product::query()->forStore($product->store_id)->whereKey($product->groupId())->lockForUpdate()->firstOrFail();
            $group = $this->group($root);
            $baseName = $this->baseName($root);

            $taken = $group->map(fn(Product $p) => $this->key($p->size, $p->color))->all();
            $wanted = [];
            foreach ($sizes === [] ? [null] : $sizes as $size) {
                foreach ($colors === [] ? [null] : $colors as $color) {
                    if (!in_array($this->key($size, $color), $taken, true)) {
                        $wanted[] = [$size, $color];
                    }
                }
            }

            if ($group->count() + count($wanted) > self::MAX_PER_MODEL) {
                throw \Illuminate\Validation\ValidationException::withMessages(['sizes' => ['هذا الموديل عليه مقاسات وألوان كثيرة (' . self::MAX_PER_MODEL . ' كحد أقصى).']]);
            }

            // The model's own row has no size or colour yet: it becomes the first one.
            if ($root->size === null && $root->color === null && $group->count() === 1 && $wanted !== []) {
                [$size, $color] = array_shift($wanted);
                $root->update(['size' => $size, 'color' => $color, 'name' => $this->nameFor($baseName, $size, $color)]);
            }

            foreach ($wanted as [$size, $color]) {
                $this->products->create($actor, [
                    'name' => $this->nameFor($baseName, $size, $color),
                    'unit' => Quantity::UNIT_PIECE,
                    'selling_price' => $root->selling_price,
                    'cost_price' => $root->cost_price,
                    'minimum_stock' => $root->minimum_stock,
                    'current_stock' => 0,
                    'size' => $size,
                    'color' => $color,
                    'category' => $root->category,
                    'season' => $root->season,
                    'variant_of' => $root->id,
                ]);
            }

            // Every size and colour can be scanned at the till at once: the ones without a barcode
            // get the shop's own, ready to print on a label.
            $this->ensureBarcodes($actor, $root);

            $this->audit->record('product.variants_added', $root, [
                'sizes' => $sizes,
                'colors' => $colors,
                'added' => count($wanted),
            ], $actor);

            return $this->group($root);
        });
    }

    /**
     * Gives every row of [product]'s model that has no barcode the shop's own EAN-13
     * (Barcode::internal), so it scans at the till and prints on a label. Rows that already have a
     * barcode keep it. Returns the model's rows.
     */
    public function ensureBarcodes(User $actor, Product $product): Collection
    {
        return DB::transaction(function () use ($actor, $product) {
            $group = $this->group($product);
            $given = [];
            foreach ($group as $row) {
                if ($row->barcode !== null && $row->barcode !== '') {
                    continue;
                }
                $code = $this->freeInternalCode($row);
                $row->update(['barcode' => $code]);
                $given[] = $row->id;
            }

            if ($given !== []) {
                $this->audit->record('product.barcodes_generated', Product::query()->find($product->groupId()) ?? $product, [
                    'products' => $given,
                ], $actor);
            }

            return $this->group($product);
        });
    }

    private function freeInternalCode(Product $row): string
    {
        for ($prefix = 20; $prefix <= 29; $prefix++) {
            $code = Barcode::internal($row->id, $prefix);
            $taken = Product::query()->forStore($row->store_id)->where('barcode', $code)->exists()
                || ProductBarcode::query()->where('store_id', $row->store_id)->where('barcode', $code)->exists();
            if (!$taken) {
                return $code;
            }
        }

        throw ApiException::conflict('BARCODE_UNAVAILABLE', 'تعذّر تجهيز باركود لهذا الصنف. أضف له باركود بنفسك.');
    }

    /** The model's name without the first row's size and colour. */
    public function baseName(Product $root): string
    {
        $label = $this->label($root->size, $root->color);
        if ($label !== '' && str_ends_with($root->name, ' ' . $label)) {
            return trim(mb_substr($root->name, 0, mb_strlen($root->name) - mb_strlen($label) - 1));
        }

        return $root->name;
    }

    public function nameFor(string $base, ?string $size, ?string $color): string
    {
        return trim($base . ' ' . $this->label($size, $color));
    }

    private function label(?string $size, ?string $color): string
    {
        return trim(($size ?? '') . ' ' . ($color ?? ''));
    }

    private function key(?string $size, ?string $color): string
    {
        return mb_strtolower(trim((string) $size)) . '|' . mb_strtolower(trim((string) $color));
    }

    /** @return list<string> trimmed, unique, non-empty, at most [max] characters each */
    private function clean(array $values, int $max): array
    {
        $out = [];
        foreach ($values as $value) {
            $value = trim((string) $value);
            if ($value !== '' && mb_strlen($value) <= $max && !in_array($value, $out, true)) {
                $out[] = $value;
            }
        }

        return array_slice($out, 0, 30);
    }
}
