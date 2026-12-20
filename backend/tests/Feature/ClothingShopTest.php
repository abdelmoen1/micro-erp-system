<?php

namespace Tests\Feature;

use App\Models\Product;
use App\Models\StockMovement;
use App\Models\Store;
use App\Models\User;
use App\Support\Barcode;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** 2.0 clothing shops: label barcodes, the whole model at once, the end-of-season sale, the stock report. */
class ClothingShopTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore('Fashion', ['business_type' => 'clothing']);
        $this->owner = $this->makeUser($this->store);
    }

    /** A model «قميص كتان» in S/M × أبيض/أزرق, stock 0 each, built through the API. */
    private function shirt(): array
    {
        $root = $this->makeProduct($this->store, ['name' => 'قميص كتان', 'barcode' => null, 'selling_price' => '45.00', 'cost_price' => '25.00', 'current_stock' => 0]);
        $rows = $this->actingAs($this->owner, 'sanctum')
            ->postJson("/api/v1/products/{$root->id}/variants", ['sizes' => ['S', 'M'], 'colors' => ['أبيض', 'أزرق']])
            ->assertCreated()
            ->json('data');

        return [$root, $rows];
    }

    public function test_every_size_and_colour_gets_its_own_scannable_barcode(): void
    {
        [$root, $rows] = $this->shirt();

        $this->assertCount(4, $rows);
        $codes = array_column($rows, 'barcode');
        $this->assertCount(4, array_unique($codes));
        foreach ($codes as $code) {
            $this->assertMatchesRegularExpression('/^2\d{12}$/', $code);
            $this->assertSame((int) substr($code, -1), Barcode::checkDigit(substr($code, 0, 12)));
            $this->assertFalse(Barcode::isGlobal($code), 'an in-store code never enters the shared catalog');
        }

        $m = collect($rows)->firstWhere(fn($r) => $r['size'] === 'M' && $r['color'] === 'أزرق');
        $this->actingAs($this->owner, 'sanctum')
            ->getJson('/api/v1/products/lookup?barcode=' . $m['barcode'])
            ->assertOk()
            ->assertJsonPath('data.id', $m['id']);
    }

    public function test_a_row_that_already_has_a_barcode_keeps_it(): void
    {
        $root = $this->makeProduct($this->store, ['name' => 'بنطلون', 'barcode' => '6901234567892', 'current_stock' => 0]);
        $rows = $this->actingAs($this->owner, 'sanctum')
            ->postJson("/api/v1/products/{$root->id}/variants", ['sizes' => ['30', '32']])
            ->assertCreated()->json('data');

        $this->assertSame('6901234567892', $rows[0]['barcode']);
        $this->assertNotNull($rows[1]['barcode']);

        // Asking again changes nothing.
        $again = $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/products/{$root->id}/variants/barcodes")->assertOk()->json('data');
        $this->assertSame(array_column($rows, 'barcode'), array_column($again, 'barcode'));
    }

    public function test_the_whole_model_changes_at_once(): void
    {
        [$root] = $this->shirt();

        $rows = $this->actingAs($this->owner, 'sanctum')->patchJson("/api/v1/products/{$root->id}/model", [
            'name' => 'قميص كتان صيفي',
            'selling_price' => '50',
            'category' => 'رجالي',
            'season' => 'صيفي',
        ])->assertOk()->json('data');

        foreach ($rows as $row) {
            $this->assertSame('50.00', $row['selling_price']);
            $this->assertSame('رجالي', $row['category']);
            $this->assertSame('صيفي', $row['season']);
            $this->assertStringStartsWith('قميص كتان صيفي ', $row['name']);
            $this->assertStringEndsWith(trim($row['size'] . ' ' . $row['color']), $row['name']);
        }

        // New sizes of the model take its section and season.
        $more = $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/products/{$root->id}/variants", ['sizes' => ['L'], 'colors' => ['أبيض']])->json('data');
        $this->assertSame('رجالي', collect($more)->firstWhere('size', 'L')['category']);
    }

    public function test_the_end_of_season_sale_marks_down_and_comes_back(): void
    {
        [$root, $rows] = $this->shirt();
        $api = $this->actingAs($this->owner, 'sanctum');

        $api->postJson('/api/v1/clothing/markdown', ['group_id' => $root->id, 'percent' => 10])->assertOk()->assertJsonPath('data.changed', 4)->assertJsonCount(4, 'data.products');
        $row = Product::find($rows[0]['id']);
        $this->assertSame('40.50', $row->selling_price);
        $this->assertSame('45.00', $row->regular_price);

        // A second markdown starts again from the regular price, never on top of the first.
        $api->postJson('/api/v1/clothing/markdown', ['group_id' => $root->id, 'percent' => 30])->assertOk();
        $this->assertSame('31.50', Product::find($rows[0]['id'])->selling_price);
        $this->assertSame('45.00', Product::find($rows[0]['id'])->regular_price);

        $api->postJson('/api/v1/clothing/markdown/end', ['group_id' => $root->id])->assertOk()->assertJsonPath('data.changed', 4);
        $row = Product::find($rows[0]['id']);
        $this->assertSame('45.00', $row->selling_price);
        $this->assertNull($row->regular_price);
    }

    public function test_a_markdown_by_section_leaves_other_sections_alone(): void
    {
        $men = $this->makeProduct($this->store, ['name' => 'جاكيت', 'category' => 'رجالي', 'season' => 'شتوي', 'selling_price' => '120.00']);
        $kids = $this->makeProduct($this->store, ['name' => 'بيجامة', 'category' => 'ولادي', 'season' => 'شتوي', 'selling_price' => '30.00']);

        $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/clothing/markdown', ['category' => 'رجالي', 'percent' => 25])->assertOk();

        $this->assertSame('90.00', $men->refresh()->selling_price);
        $this->assertSame('30.00', $kids->refresh()->selling_price);
        $this->assertNull($kids->regular_price);

        $labels = $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/clothing/labels')->assertOk()->json('data');
        $this->assertEqualsCanonicalizing(['رجالي', 'ولادي'], $labels['categories']);
        $this->assertSame(['شتوي'], $labels['seasons']);
    }

    public function test_a_cashier_cannot_change_prices_or_read_the_report(): void
    {
        [$root] = $this->shirt();
        $cashier = $this->makeUser($this->store, 'employee');
        $api = $this->actingAs($cashier, 'sanctum');

        $api->postJson('/api/v1/clothing/markdown', ['group_id' => $root->id, 'percent' => 10])->assertForbidden();
        $api->getJson('/api/v1/clothing/report')->assertForbidden();
        $api->patchJson("/api/v1/products/{$root->id}/model", ['selling_price' => '1'])->assertForbidden();
        $api->getJson('/api/v1/clothing/labels')->assertOk();
    }

    public function test_another_stores_model_is_out_of_reach(): void
    {
        $other = $this->makeStore('Other');
        $theirs = $this->makeProduct($other, ['name' => 'Theirs']);
        $api = $this->actingAs($this->owner, 'sanctum');

        $api->postJson("/api/v1/products/{$theirs->id}/variants/barcodes")->assertNotFound();
        $api->patchJson("/api/v1/products/{$theirs->id}/model", ['selling_price' => '1'])->assertNotFound();
        $api->postJson('/api/v1/clothing/markdown', ['group_id' => $theirs->id, 'percent' => 10])->assertNotFound();
        $api->postJson('/api/v1/clothing/markdown', ['product_ids' => [$theirs->id], 'percent' => 10])->assertOk()->assertJsonPath('data.changed', 0);
        $this->assertSame('10.00', $theirs->refresh()->selling_price);
    }

    public function test_the_report_finds_slow_models_broken_sizes_and_best_sellers(): void
    {
        $now = CarbonImmutable::parse('2026-12-19 12:00:00');
        CarbonImmutable::setTestNow($now);

        [$root, $rows] = $this->shirt();
        $byLabel = collect($rows)->keyBy(fn($r) => $r['size'] . ' ' . $r['color']);
        // Shirt: 5 of each came in; S أبيض sold out (best size), M sold 3 between two colours.
        foreach ($byLabel as $row) {
            $this->move($row['id'], StockMovement::TYPE_PURCHASE, 5, $now->subDays(20));
        }
        $this->move($byLabel['S أبيض']['id'], StockMovement::TYPE_SALE, -5, $now->subDays(5));
        $this->move($byLabel['M أبيض']['id'], StockMovement::TYPE_SALE, -2, $now->subDays(3));
        $this->move($byLabel['M أزرق']['id'], StockMovement::TYPE_SALE, -2, $now->subDays(2));
        // One returned: it counts back.
        $this->move($byLabel['M أزرق']['id'], StockMovement::TYPE_SALE_RETURN, 1, $now->subDays(1));

        // A coat that came in 90 days ago and never sold.
        $coat = $this->makeProduct($this->store, ['name' => 'معطف صوف', 'cost_price' => '80.00', 'current_stock' => 4]);
        Product::whereKey($coat->id)->update(['created_at' => $now->subDays(90)]);

        $report = $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/clothing/report?slow_days=60')->assertOk()->json('data');

        $this->assertSame(['معطف صوف'], array_column($report['slow'], 'name'));
        $this->assertSame(90, $report['slow'][0]['days']);
        $this->assertSame('320.00', $report['slow'][0]['cost_value']);
        $this->assertSame('320.00', $report['slow_cost_value']);

        $this->assertSame('قميص كتان', $report['broken'][0]['name']);
        $this->assertSame(['S أبيض'], $report['broken'][0]['out']);

        $this->assertSame('قميص كتان', $report['top'][0]['name']);
        $this->assertSame(8, $report['top'][0]['sold']);
        $this->assertSame([['size' => 'S', 'sold' => 5], ['size' => 'M', 'sold' => 3]], $report['top'][0]['sizes']);

        CarbonImmutable::setTestNow();
    }

    private function move(int $productId, string $type, int $quantity, CarbonImmutable $at): void
    {
        $product = Product::find($productId);
        $balance = (int) $product->current_stock + $quantity;
        $product->update(['current_stock' => $balance]);
        // Append-only: the time is set when the row is written.
        (new StockMovement())->forceFill([
            'store_id' => $this->store->id,
            'product_id' => $productId,
            'type' => $type,
            'quantity' => $quantity,
            'balance_after' => $balance,
            'created_at' => $at,
        ])->save();
    }

    public function test_the_trial_clothing_shop_is_consistent_and_feeds_the_report(): void
    {
        $this->artisan('hisbah:clothing-trial', ['--phone' => '0590000777', '--password' => 'TestOnly123'])->assertSuccessful();

        $owner = User::query()->where('phone', '0590000777')->firstOrFail();
        $store = $owner->store;
        $this->assertSame('clothing', $store->business_type);
        $this->assertSame(1, User::query()->where('store_id', $store->id)->where('role', 'employee')->count());

        // Stock equals its movements, nothing below zero, every size scans.
        $this->assertSame([], app(\App\Services\StockService::class)->drift($store->id));
        $this->assertSame(0, Product::query()->forStore($store->id)->where('current_stock', '<', 0)->count());
        $this->assertSame(0, Product::query()->forStore($store->id)->whereNull('barcode')->count());
        $this->assertGreaterThan(0, Product::query()->forStore($store->id)->whereNotNull('regular_price')->count());

        $report = $this->actingAs($owner, 'sanctum')->getJson('/api/v1/clothing/report')->assertOk()->json('data');
        $this->assertNotEmpty($report['slow']);
        $this->assertNotEmpty($report['broken']);
        $this->assertNotEmpty($report['top']);

        // A second run refuses unless told to replace the shop.
        $this->artisan('hisbah:clothing-trial', ['--phone' => '0590000777'])->assertFailed();
    }
}
