<?php

namespace App\Services;

use App\Enums\InvoiceSource;
use App\Exceptions\ApiException;
use App\Models\Invoice;
use App\Models\Product;
use App\Models\StockCount;
use App\Models\StockCountLine;
use App\Models\StockMovement;
use App\Models\Store;
use App\Models\User;
use App\Support\BusinessClock;
use App\Support\Money;
use App\Support\Quantity;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * The full shop count, the way back for a store that sold for weeks without the app.
 *
 * Counting a product sets its stock to what is on the shelf at once (an `adjustment_in/out`
 * movement referenced to the count), so the shop keeps selling while it counts and a recount just
 * corrects again from the stock at that moment. Closing the count books the shortage: as one cash
 * sale for the gap (its lines priced at today's selling price, no stock moved again since the
 * count already took it), or as a loss. Uncounted products stay as they are.
 */
class StockCountService
{
    public function __construct(
        private readonly StockService $stock,
        private readonly AuditService $audit,
    ) {}

    /** The store's open count, if any. */
    public function current(int $storeId): ?StockCount
    {
        return StockCount::query()->forStore($storeId)->where('status', StockCount::STATUS_OPEN)->latest('id')->first();
    }

    /** The last sale the app recorded (UTC), or null when the store never sold. */
    public function lastSaleAt(int $storeId): ?CarbonImmutable
    {
        $at = Invoice::query()
            ->forStore($storeId)
            ->where('source', InvoiceSource::SALE)
            ->where('status', Invoice::STATUS_ACTIVE)
            ->max('created_at');

        return $at === null ? null : CarbonImmutable::parse($at, 'UTC');
    }

    /** @throws ApiException 409 STOCK_COUNT_OPEN when the store already counts */
    public function start(User $actor, string $kind): StockCount
    {
        return DB::transaction(function () use ($actor, $kind) {
            // The store row serialises two «start» taps from two phones.
            $store = Store::query()->whereKey($actor->store_id)->lockForUpdate()->firstOrFail();

            if ($open = $this->current($store->id)) {
                throw new ApiException(409, 'STOCK_COUNT_OPEN', 'في جرد مفتوح للمحل؛ كمّله أو أنهِه أولًا.', details: ['stock_count_id' => $open->id]);
            }

            $lastSale = $this->lastSaleAt($store->id);
            $count = StockCount::create([
                'store_id' => $store->id,
                'kind' => $kind,
                'status' => StockCount::STATUS_OPEN,
                'gap_since' => $lastSale ? BusinessClock::forStore($store)->localDate($lastSale) : null,
                'created_by' => $actor->id,
            ]);

            $this->audit->record('stock_count.started', $count, ['kind' => $kind], $actor);

            return $count;
        });
    }

    /** The returning store's checklist: goods received and the debts notebook, done or not. */
    public function check(User $actor, StockCount $count, array $steps): StockCount
    {
        return DB::transaction(function () use ($actor, $count, $steps) {
            $locked = $this->lockOpen($actor, $count);
            foreach (['goods' => 'goods_done_at', 'debts' => 'debts_done_at'] as $step => $column) {
                if (array_key_exists("{$step}_done", $steps)) {
                    $locked->{$column} = $steps["{$step}_done"] ? ($locked->{$column} ?? now()) : null;
                }
            }
            $locked->save();

            return $locked;
        });
    }

    /**
     * What is on the shelf now: the product's stock becomes [$counted]. Returns the line and the
     * product with its new stock.
     *
     * @return array{0: StockCountLine, 1: Product}
     */
    public function record(User $actor, StockCount $count, int $productId, string $counted): array
    {
        return DB::transaction(function () use ($actor, $count, $productId, $counted) {
            $locked = $this->lockOpen($actor, $count);
            $product = Product::query()->forStore($actor->store_id)->whereKey($productId)->lockForUpdate()->firstOrFail();
            $counted = Quantity::of($counted);
            $before = Quantity::of($product->current_stock);
            $change = Quantity::sub($counted, $before);

            $line = StockCountLine::query()
                ->where('stock_count_id', $locked->id)
                ->where('product_id', $product->id)
                ->first() ?? new StockCountLine([
                    'stock_count_id' => $locked->id,
                    'product_id' => $product->id,
                    'stock_before' => $before,
                    'difference' => '0',
                ]);

            if (!Quantity::isZero($change)) {
                $this->stock->move(
                    $product,
                    Quantity::isNegative($change) ? StockMovement::TYPE_ADJUSTMENT_OUT : StockMovement::TYPE_ADJUSTMENT_IN,
                    $change,
                    $actor,
                    "جرد شامل #{$locked->id}",
                    'stock_count',
                    $locked->id,
                );
            }

            $line->fill([
                'counted' => $counted,
                'difference' => Quantity::add($line->difference, $change),
                'counted_by' => $actor->id,
            ])->save();

            $this->audit->record('stock.counted', $product, [
                'stock_count_id' => $locked->id,
                'balance_before' => Quantity::format($before, $product->unit),
                'counted' => Quantity::format($counted, $product->unit),
            ], $actor);

            return [$line->setRelation('product', $product), $product];
        });
    }

    /**
     * The count's totals, from its lines and today's prices (frozen on the count once closed).
     *
     * @return array{counted: int, products: int, shortage_value: string, shortage_cost: string,
     *     overage_value: string, shortage_lines: int, overage_lines: int, missing_cost: int}
     */
    public function summary(StockCount $count): array
    {
        $lines = $this->differenceLines($count);
        $shortages = $lines->filter(fn(StockCountLine $l) => Quantity::isNegative($l->difference));
        $overages = $lines->reject(fn(StockCountLine $l) => Quantity::isNegative($l->difference));

        $summary = [
            'counted' => $count->lines()->count(),
            'products' => Product::query()->forStore($count->store_id)->active()->count(),
            'shortage_value' => Money::sum($shortages->map(fn($l) => Money::times($l->product->selling_price, Quantity::negate($l->difference)))),
            'shortage_cost' => Money::sum($shortages->filter(fn($l) => $l->product->cost_price !== null)
                ->map(fn($l) => Money::times($l->product->cost_price, Quantity::negate($l->difference)))),
            'overage_value' => Money::sum($overages->map(fn($l) => Money::times($l->product->selling_price, $l->difference))),
            'shortage_lines' => $shortages->count(),
            'overage_lines' => $overages->count(),
            'missing_cost' => $shortages->filter(fn($l) => $l->product->cost_price === null)->count(),
        ];

        if (!$count->isOpen()) {
            // What the owner saw when closing, not today's prices.
            $summary['shortage_value'] = Money::of($count->shortage_value);
            $summary['shortage_cost'] = Money::of($count->shortage_cost);
            $summary['overage_value'] = Money::of($count->overage_value);
        }

        return $summary;
    }

    /** @return Collection<int, StockCountLine> lines whose count changed the stock, with their product */
    public function differenceLines(StockCount $count): Collection
    {
        return $count->lines()
            ->with('product')
            ->where('difference', '<>', 0)
            ->orderBy('difference')
            ->get();
    }

    /**
     * Ends the count. `sales`: the shortages (less [$lossProductIds]) become one paid cash sale
     * dated [$salesDate] (default: the day before the count started); `loss`: they stay a loss.
     */
    public function close(User $actor, StockCount $count, string $settlement, array $lossProductIds = [], ?string $salesDate = null): StockCount
    {
        return DB::transaction(function () use ($actor, $count, $settlement, $lossProductIds, $salesDate) {
            $locked = $this->lockOpen($actor, $count);
            $summary = $this->summary($locked);
            $lossIds = array_map('intval', $lossProductIds);
            $shortages = $this->differenceLines($locked)->filter(fn(StockCountLine $l) => Quantity::isNegative($l->difference));

            $sold = $settlement === StockCount::SETTLE_SALES
                ? $shortages->reject(fn(StockCountLine $l) => in_array($l->product_id, $lossIds, true))
                : collect();

            foreach ($shortages as $line) {
                $line->update(['treatment' => $sold->contains('id', $line->id) ? StockCountLine::TREATMENT_SOLD : StockCountLine::TREATMENT_LOSS]);
            }

            $clock = BusinessClock::forStore($actor->store);
            $day = $salesDate ?? CarbonImmutable::parse($locked->created_at)->setTimezone($clock->timezone())->subDay()->toDateString();
            $invoice = $sold->isEmpty() ? null : $this->gapSale($actor, $locked, $sold, $day, $clock);

            $locked->fill([
                'status' => StockCount::STATUS_CLOSED,
                'settlement' => $settlement,
                'sales_date' => $invoice ? $day : null,
                'invoice_id' => $invoice?->id,
                'shortage_value' => $summary['shortage_value'],
                'shortage_cost' => $summary['shortage_cost'],
                'overage_value' => $summary['overage_value'],
                'sold_value' => $invoice ? Money::of($invoice->total_amount) : '0.00',
                'closed_by' => $actor->id,
                'closed_at' => now(),
            ])->save();

            $this->audit->record('stock_count.closed', $locked, [
                'settlement' => $settlement,
                'counted' => $summary['counted'],
                'shortage_value' => $summary['shortage_value'],
                'overage_value' => $summary['overage_value'],
                'invoice_id' => $invoice?->id,
                'sold_value' => $locked->sold_value,
                'loss_product_ids' => $shortages->pluck('product_id')->diff($sold->pluck('product_id'))->values()->all(),
            ], $actor);

            return $locked;
        });
    }

    /**
     * The gap's sales as one paid cash invoice. The count's adjustments already took the goods, so
     * no `sale` movement is written: a void of this invoice cancels the revenue and leaves the
     * counted stock as it is (SaleService::restoreStock finds nothing to put back).
     *
     * @param Collection<int, StockCountLine> $lines
     */
    private function gapSale(User $actor, StockCount $count, Collection $lines, string $day, BusinessClock $clock): ?Invoice
    {
        $items = $lines->map(function (StockCountLine $line) {
            $product = $line->product;
            $quantity = Quantity::negate($line->difference);
            $price = Money::of($product->selling_price);

            return [
                'product_id' => $product->id,
                'item_name' => $product->name,
                'unit' => $product->unit,
                'quantity' => $quantity,
                'pack_size' => null,
                'unit_price' => $price,
                'unit_cost' => $product->cost_price === null ? null : Money::of($product->cost_price),
                'total' => Money::times($price, $quantity),
            ];
        })->values();

        $total = Money::sum($items->pluck('total'));
        if (!Money::isPositive($total)) {
            return null;
        }

        $since = $count->gap_since?->format('d/m/Y');
        $invoice = new Invoice([
            'store_id' => $actor->store_id,
            'customer_id' => null,
            'total_amount' => $total,
            'discount_amount' => '0.00',
            'paid_amount' => $total,
            'status' => Invoice::STATUS_ACTIVE,
            'has_debt' => false,
            'payment_method' => 'cash',
            'source' => InvoiceSource::SALE,
            'notes' => $since
                ? "مبيعات فترة الانقطاع (من {$since}) من الجرد الشامل #{$count->id}"
                : "مبيعات فترة الانقطاع من الجرد الشامل #{$count->id}",
            'created_by' => $actor->id,
        ]);

        // On the chosen day (end of it), never in the future.
        $at = CarbonImmutable::parse($day, $clock->timezone())->setTime(23, 59)->utc();
        $invoice->created_at = $at->isFuture() ? now() : $at;
        $invoice->save();
        $invoice->items()->createMany($items->all());

        $this->audit->record('sale.created', $invoice, [
            'customer_id' => null,
            'total_amount' => $total,
            'discount_amount' => '0.00',
            'paid_amount' => $total,
            'debt_id' => null,
            'debt_amount' => '0.00',
            'flags' => [],
            'stock_count_id' => $count->id,
        ], $actor);

        return $invoice;
    }

    /** @throws ApiException 409 STOCK_COUNT_CLOSED */
    private function lockOpen(User $actor, StockCount $count): StockCount
    {
        $locked = StockCount::query()->forStore($actor->store_id)->whereKey($count->id)->lockForUpdate()->firstOrFail();
        if (!$locked->isOpen()) {
            throw ApiException::conflict('STOCK_COUNT_CLOSED', 'هذا الجرد منتهي.');
        }

        return $locked;
    }
}
