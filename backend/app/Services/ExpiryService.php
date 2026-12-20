<?php

namespace App\Services;

use App\Models\Product;
use App\Models\ProductBatch;
use App\Models\User;
use App\Support\Quantity;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

/**
 * Expiry dates (pharmacies, perfume shops). A batch records what arrived with one expiry date.
 * What is left of each batch is worked out from the product's stock, on the rule every pharmacy
 * follows: what expires first is sold first. So the stock on the shelf belongs to the batches that
 * expire last, and no sale, return or count has to know about batches.
 */
class ExpiryService
{
    public function __construct(private readonly AuditService $audit) {}

    /**
     * The product's batches, soonest expiry first, each with `remaining` (what is still on the
     * shelf of it) and `days_left` (negative once expired).
     *
     * @return list<array{batch: ProductBatch, remaining: string, days_left: int}>
     */
    public function batchesOf(Product $product, ?string $today = null): array
    {
        return $this->allocate($product, $product->batches()->get(), $today);
    }

    /**
     * Active products of the store with goods on the shelf that expire within [days] (or have
     * expired), soonest first: one row per batch that still has something left.
     *
     * @return list<array{product: Product, batch: ProductBatch, remaining: string, days_left: int}>
     */
    public function expiring(int $storeId, int $days, ?string $today = null): array
    {
        $today = $today ?? CarbonImmutable::now(config('app.timezone'))->toDateString();
        $limit = CarbonImmutable::parse($today)->addDays($days)->toDateString();

        $productIds = ProductBatch::query()
            ->forStore($storeId)
            ->whereDate('expiry_date', '<=', $limit)
            ->distinct()
            ->pluck('product_id');

        $rows = [];
        Product::query()
            ->forStore($storeId)
            ->active()
            ->whereIn('id', $productIds)
            ->with('batches')
            ->get()
            ->each(function (Product $product) use (&$rows, $limit, $today) {
                foreach ($this->allocate($product, $product->batches, $today) as $row) {
                    if ($row['batch']->expiry_date->toDateString() <= $limit && Quantity::compare($row['remaining'], 0) > 0) {
                        $rows[] = ['product' => $product] + $row;
                    }
                }
            });

        usort($rows, fn(array $a, array $b) => $a['days_left'] <=> $b['days_left']);

        return $rows;
    }

    public function add(User $actor, Product $product, string $expiryDate, string $quantity, ?int $purchaseInvoiceId = null): ProductBatch
    {
        $batch = ProductBatch::create([
            'store_id' => $product->store_id,
            'product_id' => $product->id,
            'expiry_date' => $expiryDate,
            'quantity' => Quantity::of($quantity),
            'purchase_invoice_id' => $purchaseInvoiceId,
            'created_by' => $actor->id,
        ]);

        if ($purchaseInvoiceId === null) {
            $this->audit->record('product.batch_added', $product, [
                'batch_id' => $batch->id,
                'expiry_date' => $expiryDate,
                'quantity' => Quantity::format($batch->quantity, $product->unit),
            ], $actor);
        }

        return $batch;
    }

    public function remove(User $actor, Product $product, ProductBatch $batch): void
    {
        $this->audit->record('product.batch_removed', $product, [
            'batch_id' => $batch->id,
            'expiry_date' => $batch->expiry_date->toDateString(),
            'quantity' => Quantity::format($batch->quantity, $product->unit),
        ], $actor);
        $batch->delete();
    }

    /** @param Collection<int, ProductBatch> $batches */
    private function allocate(Product $product, Collection $batches, ?string $today): array
    {
        $today = CarbonImmutable::parse($today ?? CarbonImmutable::now(config('app.timezone'))->toDateString())->startOfDay();
        $left = Quantity::compare($product->current_stock, 0) > 0 ? Quantity::of($product->current_stock) : Quantity::of(0);

        // The shelf holds the batches that expire last: hand the stock out from the latest one back.
        $remaining = [];
        foreach ($batches->sortByDesc(fn(ProductBatch $b) => $b->expiry_date->toDateString() . sprintf('%012d', $b->id)) as $batch) {
            $take = Quantity::compare($batch->quantity, $left) <= 0 ? Quantity::of($batch->quantity) : $left;
            $remaining[$batch->id] = $take;
            $left = Quantity::sub($left, $take);
        }

        return $batches
            ->sortBy(fn(ProductBatch $b) => $b->expiry_date->toDateString() . sprintf('%012d', $b->id))
            ->map(fn(ProductBatch $batch) => [
                'batch' => $batch,
                'remaining' => $remaining[$batch->id] ?? Quantity::of(0),
                'days_left' => (int) $today->diffInDays(CarbonImmutable::parse($batch->expiry_date->toDateString())->startOfDay(), false),
            ])
            ->values()
            ->all();
    }
}
