<?php

namespace Tests\Feature;

use App\Models\Invoice;
use App\Models\Product;
use App\Models\StockCount;
use App\Models\StockMovement;
use App\Models\Store;
use App\Models\User;
use App\Services\SaleService;
use App\Support\Quantity;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** Full shop count: the way back for a store that sold for weeks without the app. */
class StockCountTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store);
    }

    private function api(?User $user = null)
    {
        return $this->actingAs($user ?? $this->owner, 'sanctum');
    }

    private function start(?User $user = null)
    {
        return $this->api($user)->postJson('/api/v1/stock-counts', ['kind' => 'catch_up'], $this->idem());
    }

    private function countShelf(int $countId, Product $product, string|int $counted, ?User $user = null)
    {
        return $this->api($user)->postJson("/api/v1/stock-counts/{$countId}/lines", [
            'product_id' => $product->id,
            'counted' => $counted,
        ], $this->idem());
    }

    private function close(int $countId, array $body = ['settlement' => 'sales'])
    {
        return $this->api()->postJson("/api/v1/stock-counts/{$countId}/close", $body, $this->idem());
    }

    private function assertInvariant(Product $product): void
    {
        $product->refresh();
        $this->assertSame($product->current_stock, Quantity::of($product->movements()->sum('quantity')), 'current_stock = Σ movements');
    }

    public function test_a_store_idle_for_weeks_is_offered_the_way_back(): void
    {
        $this->travelTo(Carbon::parse('2026-11-01 10:00', 'UTC'));
        app(SaleService::class)->create($this->owner, [
            'paid_amount' => '20.00',
            'payment_method' => 'cash',
            'items' => [['product_id' => $this->makeProduct($this->store)->id, 'quantity' => 2]],
        ]);
        $this->travelTo(Carbon::parse('2026-11-20 10:00', 'UTC'));

        $this->api()->getJson('/api/v1/stock-counts/current')
            ->assertOk()
            ->assertJsonPath('stock_count', null)
            ->assertJsonPath('idle_days', 19)
            ->assertJsonPath('suggest_catch_up', true);

        $id = $this->start()->assertCreated()
            ->assertJsonPath('stock_count.gap_since', '2026-11-01')
            ->assertJsonPath('stock_count.status', 'open')
            ->json('stock_count.id');

        // One open count per store; Home now shows the count, not the suggestion.
        $this->start()->assertStatus(409)->assertJsonPath('code', 'STOCK_COUNT_OPEN');
        $this->api()->getJson('/api/v1/stock-counts/current')
            ->assertJsonPath('stock_count.id', $id)
            ->assertJsonPath('suggest_catch_up', false);
    }

    public function test_counting_sets_the_shelf_stock_at_once_and_a_recount_corrects_again(): void
    {
        $rice = $this->makeProduct($this->store, ['name' => 'Rice', 'current_stock' => 40, 'selling_price' => '5.00', 'cost_price' => '4.00']);
        $id = $this->start()->json('stock_count.id');

        $this->countShelf($id, $rice, 25)->assertCreated()
            ->assertJsonPath('line.stock_before', '40')
            ->assertJsonPath('line.counted', '25')
            ->assertJsonPath('line.difference', '-15')
            ->assertJsonPath('line.value', '75.00')
            ->assertJsonPath('product.current_stock', '25')
            ->assertJsonPath('summary.counted', 1)
            ->assertJsonPath('summary.shortage_value', '75.00')
            ->assertJsonPath('summary.shortage_cost', '60.00');

        $movement = StockMovement::where('reference_type', 'stock_count')->sole();
        $this->assertSame(StockMovement::TYPE_ADJUSTMENT_OUT, $movement->type);
        $this->assertSame($id, $movement->reference_id);

        // The shop keeps selling while it counts: a sale after the count is not the gap's.
        app(SaleService::class)->create($this->owner, [
            'paid_amount' => '10.00',
            'payment_method' => 'cash',
            'items' => [['product_id' => $rice->id, 'quantity' => 2]],
        ]);
        $this->assertSame('23.000', $rice->refresh()->current_stock);

        // A miscount: counted again from the stock at that moment; the line adds the corrections.
        $this->countShelf($id, $rice, 24)->assertCreated()
            ->assertJsonPath('line.stock_before', '40')
            ->assertJsonPath('line.difference', '-14')
            ->assertJsonPath('product.current_stock', '24');
        $this->assertInvariant($rice);

        // The count's corrections are fixed by counting again, never reversed by hand.
        $this->api()->postJson("/api/v1/stock-movements/{$movement->id}/reverse", ['reason' => 'x'], $this->idem())
            ->assertStatus(409)
            ->assertJsonPath('code', 'MOVEMENT_FROM_STOCK_COUNT');
    }

    public function test_closing_books_the_shortage_as_one_cash_sale_for_the_gap(): void
    {
        $this->travelTo(Carbon::parse('2026-11-20 09:00', 'UTC'));
        $rice = $this->makeProduct($this->store, ['name' => 'Rice', 'current_stock' => 40, 'selling_price' => '5.00', 'cost_price' => '4.00']);
        $sugar = $this->makeProduct($this->store, ['name' => 'Sugar', 'unit' => 'kg', 'current_stock' => '10.000', 'selling_price' => '6.00']);
        $glass = $this->makeProduct($this->store, ['name' => 'Glass', 'current_stock' => 8, 'selling_price' => '3.00']);
        $found = $this->makeProduct($this->store, ['name' => 'Found', 'current_stock' => 2, 'selling_price' => '1.00']);
        $id = $this->start()->json('stock_count.id');

        $this->travelTo(Carbon::parse('2026-11-21 12:00', 'UTC'));
        $this->countShelf($id, $rice, 30)->assertCreated();
        $this->countShelf($id, $sugar, '7.250')->assertCreated();
        $this->countShelf($id, $glass, 5)->assertCreated();
        $this->countShelf($id, $found, 6)->assertCreated();

        $this->api()->getJson("/api/v1/stock-counts/{$id}")
            ->assertOk()
            ->assertJsonPath('summary.shortage_lines', 3)
            ->assertJsonPath('summary.overage_lines', 1)
            ->assertJsonPath('summary.shortage_value', '75.50')
            ->assertJsonPath('summary.overage_value', '4.00')
            ->assertJsonCount(4, 'differences');

        // The broken glasses were not sold: they stay a loss.
        $response = $this->close($id, ['settlement' => 'sales', 'loss_product_ids' => [$glass->id]])
            ->assertOk()
            ->assertJsonPath('stock_count.status', 'closed')
            ->assertJsonPath('stock_count.settlement', 'sales')
            ->assertJsonPath('stock_count.sales_date', '2026-11-19')
            ->assertJsonPath('stock_count.sold_value', '66.50');

        $invoice = Invoice::with('items')->findOrFail($response->json('stock_count.invoice_id'));
        $this->assertSame('66.50', $invoice->total_amount);
        $this->assertSame('66.50', $invoice->paid_amount);
        $this->assertSame('cash', $invoice->payment_method);
        $this->assertFalse($invoice->has_debt);
        $this->assertSame('2026-11-19', $invoice->created_at->setTimezone('Asia/Gaza')->toDateString());
        $this->assertEqualsCanonicalizing(['Rice', 'Sugar'], $invoice->items->pluck('item_name')->all());
        $this->assertSame('4.00', $invoice->items->firstWhere('item_name', 'Rice')->unit_cost);

        // The count already took the goods: the sale moves no stock, and its void puts none back.
        $this->assertSame(0, StockMovement::where('reference_type', 'invoice')->where('reference_id', $invoice->id)->count());
        $this->api()->postJson("/api/v1/sales/{$invoice->id}/void", ['reason' => 'خطأ'], $this->idem())->assertOk();
        $this->assertSame('30.000', $rice->refresh()->current_stock);
        $this->assertInvariant($rice);
        $this->assertInvariant($sugar);

        $this->assertDatabaseHas('stock_count_lines', ['product_id' => $glass->id, 'treatment' => 'loss']);
        $this->assertDatabaseHas('stock_count_lines', ['product_id' => $rice->id, 'treatment' => 'sold']);
        $this->countShelf($id, $rice, 1)->assertStatus(409)->assertJsonPath('code', 'STOCK_COUNT_CLOSED');
        $this->start()->assertCreated();
    }

    public function test_closing_as_a_loss_books_no_sale(): void
    {
        $rice = $this->makeProduct($this->store, ['current_stock' => 10]);
        $id = $this->start()->json('stock_count.id');
        $this->countShelf($id, $rice, 4)->assertCreated();

        $this->close($id, ['settlement' => 'loss'])
            ->assertOk()
            ->assertJsonPath('stock_count.invoice_id', null)
            ->assertJsonPath('stock_count.sold_value', '0.00')
            ->assertJsonPath('summary.shortage_value', '60.00');

        $this->assertSame(0, Invoice::count());
        $this->assertSame('4.000', $rice->refresh()->current_stock);
    }

    public function test_the_products_list_splits_counted_from_pending(): void
    {
        $a = $this->makeProduct($this->store, ['name' => 'A tea', 'current_stock' => 5]);
        $b = $this->makeProduct($this->store, ['name' => 'B rice', 'current_stock' => 5]);
        $c = $this->makeProduct($this->store, ['name' => 'C oil', 'current_stock' => 5]);
        $id = $this->start()->json('stock_count.id');
        $this->countShelf($id, $a, 5)->assertCreated();
        $this->countShelf($id, $b, 3)->assertCreated();

        $list = fn(string $query) => $this->api()->getJson("/api/v1/stock-counts/{$id}/products?{$query}")->assertOk();

        $this->assertSame([$c->id], $list('status=pending')->json('data.*.product.id'));
        $this->assertSame([$a->id, $b->id], $list('status=counted')->json('data.*.product.id'));
        $this->assertSame([$b->id], $list('status=diff')->json('data.*.product.id'));
        $all = $list('search=rice');
        $all->assertJsonPath('data.0.line.counted', '3')->assertJsonPath('meta.total', 1);
        $this->assertNull($list('status=pending')->json('data.0.line'));
    }

    public function test_the_checklist_marks_goods_and_debts_done(): void
    {
        $id = $this->start()->json('stock_count.id');

        $this->api()->patchJson("/api/v1/stock-counts/{$id}", ['goods_done' => true])
            ->assertOk()
            ->assertJsonPath('stock_count.goods_done', true)
            ->assertJsonPath('stock_count.debts_done', false);
        $this->api()->patchJson("/api/v1/stock-counts/{$id}", ['goods_done' => false, 'debts_done' => true])
            ->assertJsonPath('stock_count.goods_done', false)
            ->assertJsonPath('stock_count.debts_done', true);
    }

    public function test_counts_are_for_owners_and_managers_of_the_store_only(): void
    {
        $employee = $this->makeUser($this->store, 'employee');
        $this->start($employee)->assertForbidden();
        $this->api($employee)->getJson('/api/v1/stock-counts/current')->assertForbidden();

        $manager = $this->makeUser($this->store, 'manager');
        $id = $this->start($manager)->assertCreated()->json('stock_count.id');

        $other = $this->makeStore('Other');
        $intruder = $this->makeUser($other);
        $this->api($intruder)->getJson("/api/v1/stock-counts/{$id}")->assertNotFound();
        $this->countShelf($id, $this->makeProduct($this->store), 1, $intruder)->assertNotFound();

        // Another store's product is unknown here.
        $foreign = $this->makeProduct($other);
        $this->countShelf($id, $foreign, 1, $manager)->assertUnprocessable()->assertJsonValidationErrors('product_id');
    }

    public function test_a_piece_product_is_counted_in_whole_pieces(): void
    {
        $product = $this->makeProduct($this->store, ['current_stock' => 5]);
        $id = $this->start()->json('stock_count.id');

        $this->countShelf($id, $product, '2.5')->assertUnprocessable()->assertJsonValidationErrors('counted');
        $this->countShelf($id, $product, -1)->assertUnprocessable()->assertJsonValidationErrors('counted');
        $this->assertSame('5.000', $product->refresh()->current_stock);
    }
}
