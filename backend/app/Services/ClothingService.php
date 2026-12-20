<?php

namespace App\Services;

use App\Models\Product;
use App\Models\StockMovement;
use App\Models\User;
use App\Support\Money;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * 2.0 clothing shops (2026-12-19): what a clothing model needs beyond one product row.
 *
 * - The whole model at once: its name, prices, section and season, copied to every size and colour.
 * - The end-of-season sale (تصفية): a % off a model, a section or a season. The price before it is
 *   kept in regular_price and comes back when the sale ends. The till sells at selling_price as
 *   always, so sales, returns, profit and the phone's offline copy need no change.
 * - What to do about the stock: models that stopped selling, models with sizes sold out while the
 *   rest still sells, and what sells best by size.
 */
class ClothingService
{
    /** Sales, returns and their voids move stock; these say what left the shop for customers. */
    private const SALE_TYPES = [
        StockMovement::TYPE_SALE,
        StockMovement::TYPE_SALE_VOID,
        StockMovement::TYPE_SALE_RETURN,
        StockMovement::TYPE_SALE_RETURN_VOID,
    ];

    public function __construct(
        private readonly ProductVariantService $variants,
        private readonly AuditService $audit,
    ) {}

    /**
     * Changes the whole model: [data] may hold name (the model's name, sizes and colours are added
     * back to each row), selling_price, cost_price, minimum_stock, category, season.
     * A model under a markdown gets its new selling price as the price after the markdown.
     */
    public function updateModel(User $actor, Product $product, array $data): Collection
    {
        return DB::transaction(function () use ($actor, $product, $data) {
            $rows = $this->variants->group($product);
            $root = $rows->first();
            $base = isset($data['name']) ? trim($data['name']) : $this->variants->baseName($root);

            foreach ($rows as $row) {
                $changes = array_intersect_key($data, array_flip(['selling_price', 'cost_price', 'minimum_stock', 'category', 'season']));
                if (isset($data['name'])) {
                    $changes['name'] = $this->variants->nameFor($base, $row->size, $row->color);
                }
                $row->update($changes);
            }

            $this->audit->record('product.model_updated', $root, ['changes' => $data, 'rows' => $rows->count()], $actor);

            return $this->variants->group($product);
        });
    }

    /**
     * Puts [percent] % off every active product the scope picks: [productIds] (a model's rows), or
     * every product of a [category] and/or [season]. A product already marked down is marked down
     * again from its regular price, never twice. Prices are rounded to the half shekel.
     *
     * @param list<int> $productIds
     * @return Collection<int, Product> the products that changed
     */
    public function markdown(User $actor, int $percent, array $productIds = [], ?string $category = null, ?string $season = null): Collection
    {
        if ($percent < 1 || $percent > 90) {
            throw ValidationException::withMessages(['percent' => ['الخصم بين 1% و 90%.']]);
        }

        return DB::transaction(function () use ($actor, $percent, $productIds, $category, $season) {
            $products = $this->scope($actor, $productIds, $category, $season)->lockForUpdate()->get();
            foreach ($products as $product) {
                $regular = $product->regular_price ?? $product->selling_price;
                $product->update([
                    'regular_price' => $regular,
                    'selling_price' => $this->priceAfter($regular, $percent),
                ]);
            }

            if ($products->isNotEmpty()) {
                $this->audit->record('product.markdown', $products->first(), [
                    'percent' => $percent,
                    'products' => $products->pluck('id')->all(),
                    'category' => $category,
                    'season' => $season,
                ], $actor);
            }

            return $products;
        });
    }

    /**
     * Ends the markdown on the products the scope picks: each goes back to its regular price.
     *
     * @param list<int> $productIds
     */
    public function endMarkdown(User $actor, array $productIds = [], ?string $category = null, ?string $season = null): Collection
    {
        return DB::transaction(function () use ($actor, $productIds, $category, $season) {
            $products = $this->scope($actor, $productIds, $category, $season)
                ->whereNotNull('regular_price')
                ->lockForUpdate()
                ->get();
            foreach ($products as $product) {
                $product->update(['selling_price' => $product->regular_price, 'regular_price' => null]);
            }

            if ($products->isNotEmpty()) {
                $this->audit->record('product.markdown_ended', $products->first(), [
                    'products' => $products->pluck('id')->all(),
                ], $actor);
            }

            return $products;
        });
    }

    /** The store's sections and seasons, most used first, for the pickers. */
    public function labels(int $storeId): array
    {
        $count = fn(string $column) => Product::query()
            ->forStore($storeId)
            ->whereNotNull($column)
            ->where($column, '<>', '')
            ->select($column, DB::raw('count(*) as n'))
            ->groupBy($column)
            ->orderByDesc('n')
            ->pluck($column)
            ->values()
            ->all();

        return ['categories' => $count('category'), 'seasons' => $count('season')];
    }

    /**
     * The clothing stock report. Models are the unit: a model is its rows (sizes and colours).
     *
     * - slow: models with goods on the shelf and nothing sold for [slowDays] days (or never, if
     *   they came in before that), oldest first, with the money tied up in them at cost.
     * - broken: models that sold in the last 30 days and have some sizes/colours sold out while
     *   others are on the shelf: what to re-order or put on sale.
     * - top: the models that sold most in the last 30 days, with how many of each size.
     */
    public function report(int $storeId, int $slowDays = 60, ?CarbonImmutable $now = null): array
    {
        $now ??= CarbonImmutable::now();
        $since = $now->subDays(30);

        $products = Product::query()
            ->forStore($storeId)
            ->active()
            ->get(['id', 'name', 'variant_of', 'size', 'color', 'category', 'current_stock', 'cost_price', 'selling_price', 'regular_price', 'created_at']);

        $ids = $products->pluck('id')->all();
        $lastSale = $ids === [] ? collect() : StockMovement::query()
            ->where('store_id', $storeId)
            ->where('type', StockMovement::TYPE_SALE)
            ->whereIn('product_id', $ids)
            ->groupBy('product_id')
            ->select('product_id', DB::raw('max(created_at) as last_at'))
            ->pluck('last_at', 'product_id');

        // A sale movement takes stock out (negative); its void and a return put it back.
        $sold = $ids === [] ? collect() : StockMovement::query()
            ->where('store_id', $storeId)
            ->whereIn('type', self::SALE_TYPES)
            ->whereIn('product_id', $ids)
            ->where('created_at', '>=', $since)
            ->groupBy('product_id')
            ->select('product_id', DB::raw('sum(quantity) as moved'))
            ->pluck('moved', 'product_id')
            ->map(fn($moved) => max(0, -(int) $moved));

        $models = $products->groupBy(fn(Product $p) => $p->variant_of ?? $p->id);

        $slow = [];
        $broken = [];
        $top = [];
        foreach ($models as $groupId => $rows) {
            $root = $rows->firstWhere('id', $groupId) ?? $rows->first();
            $name = $rows->count() > 1 || $root->size !== null || $root->color !== null
                ? $this->variants->baseName($root)
                : $root->name;
            $onShelf = $rows->filter(fn(Product $p) => (float) $p->current_stock > 0);
            $pieces = (int) $onShelf->sum(fn(Product $p) => (float) $p->current_stock);
            $soldPieces = (int) $rows->sum(fn(Product $p) => $sold[$p->id] ?? 0);
            $last = $rows->map(fn(Product $p) => $lastSale[$p->id] ?? null)->filter()->max();
            $lastAt = $last ? CarbonImmutable::parse($last) : null;
            $arrived = CarbonImmutable::parse($rows->min('created_at'));

            $base = [
                'group_id' => (int) $groupId,
                'name' => $name,
                'category' => $root->category,
                'pieces' => $pieces,
                'on_sale' => $rows->contains(fn(Product $p) => $p->regular_price !== null),
            ];

            $quietSince = $lastAt ?? $arrived;
            if ($pieces > 0 && $quietSince->lt($now->subDays($slowDays))) {
                $slow[] = $base + [
                    'days' => (int) $quietSince->diffInDays($now),
                    'last_sold_at' => $lastAt?->toDateString(),
                    'cost_value' => Money::sum($onShelf->filter(fn(Product $p) => $p->cost_price !== null)
                        ->map(fn(Product $p) => Money::times($p->cost_price, $p->current_stock))),
                ];
            }

            $out = $rows->filter(fn(Product $p) => (float) $p->current_stock <= 0);
            if ($rows->count() > 1 && $soldPieces > 0 && $out->isNotEmpty() && $onShelf->isNotEmpty()) {
                $broken[] = $base + [
                    'sold' => $soldPieces,
                    'out' => $out->map(fn(Product $p) => $this->label($p))->values()->all(),
                ];
            }

            if ($soldPieces > 0) {
                $bySize = [];
                foreach ($rows as $row) {
                    $n = $sold[$row->id] ?? 0;
                    if ($n > 0) {
                        $key = $row->size ?? $this->label($row);
                        $bySize[$key] = ($bySize[$key] ?? 0) + $n;
                    }
                }
                arsort($bySize);
                $top[] = $base + [
                    'sold' => $soldPieces,
                    'sizes' => array_map(fn($size, $n) => ['size' => (string) $size, 'sold' => $n], array_keys($bySize), $bySize),
                ];
            }
        }

        usort($slow, fn($a, $b) => $b['days'] <=> $a['days']);
        usort($broken, fn($a, $b) => $b['sold'] <=> $a['sold']);
        usort($top, fn($a, $b) => $b['sold'] <=> $a['sold']);

        return [
            'slow_days' => $slowDays,
            'slow' => array_slice($slow, 0, 50),
            'slow_cost_value' => Money::sum(array_column($slow, 'cost_value')),
            'broken' => array_slice($broken, 0, 50),
            'top' => array_slice($top, 0, 20),
        ];
    }

    private function label(Product $p): string
    {
        $label = trim(($p->size ?? '') . ' ' . ($p->color ?? ''));

        return $label === '' ? $p->name : $label;
    }

    /** 10 % off 45 → 40.50; rounded to the half shekel, never below 0.50. */
    private function priceAfter(string $regular, int $percent): string
    {
        $cents = (int) round((float) $regular * 100 * (100 - $percent) / 100);
        $halves = max(1, (int) round($cents / 50));

        return Money::of((string) ($halves * 50 / 100));
    }

    private function scope(User $actor, array $productIds, ?string $category, ?string $season)
    {
        if ($productIds === [] && $category === null && $season === null) {
            throw ValidationException::withMessages(['scope' => ['اختر موديلًا أو قسمًا أو موسمًا.']]);
        }

        return Product::query()
            ->forStore($actor->store_id)
            ->active()
            ->when($productIds !== [], fn($q) => $q->whereIn('id', $productIds))
            ->when($category !== null, fn($q) => $q->where('category', $category))
            ->when($season !== null, fn($q) => $q->where('season', $season));
    }
}
