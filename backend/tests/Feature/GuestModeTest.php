<?php

namespace Tests\Feature;

use App\Models\CatalogProduct;
use App\Models\Customer;
use App\Models\Debt;
use App\Models\Invoice;
use App\Models\Product;
use App\Models\PurchaseReturn;
use App\Models\SaleReturn;
use App\Models\Store;
use App\Models\Supplier;
use App\Models\User;
use App\Services\Demo\DemoStoreService;
use App\Services\StockService;
use App\Support\Money;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * Guest mode (2026-11-29): «جرّب كضيف» opens a sample store that looks a month old — the shared
 * catalog on the shelf, deliveries, sales, debts, running costs — and goes away with the guest.
 */
class GuestModeTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $shop;

    protected function setUp(): void
    {
        parent::setUp();
        // 14:00 in Gaza: today already has sales.
        $this->travelTo(CarbonImmutable::parse('2026-11-15 12:00:00', 'UTC'));
        $this->shop = $this->makeStore('Real shop');
        $this->makeUser($this->shop);

        // The shared catalog: 30 items a real shop sells, 2 by weight, 4 no shop prices any more.
        for ($n = 1; $n <= 30; $n++) {
            $barcode = $this->ean('729' . sprintf('%09d', 4000 + $n));
            $catalog = CatalogProduct::create(['barcode' => $barcode, 'name' => "صنف {$n}", 'unit' => $n <= 2 ? 'kg' : 'piece']);
            if ($n <= 26) {
                $this->makeProduct($this->shop, [
                    'barcode' => $barcode,
                    'name' => "صنف {$n}",
                    'unit' => $n <= 2 ? 'kg' : 'piece',
                    'catalog_product_id' => $catalog->id,
                    'selling_price' => (string) (2 + $n),
                    'cost_price' => (string) (1.5 + $n),
                    'current_stock' => 50,
                ] + ($n % 5 === 0 ? ['pack_size' => 12, 'pack_price' => (string) ((2 + $n) * 11)] : []));
            }
        }
    }

    private function ean(string $twelve): string
    {
        $sum = 0;
        foreach (str_split(strrev($twelve)) as $i => $digit) {
            $sum += (int) $digit * ($i % 2 === 0 ? 3 : 1);
        }

        return $twelve . ((10 - $sum % 10) % 10);
    }

    /** @return array{0: string, 1: Store} the guest's token and sample store */
    private function guest(): array
    {
        $response = $this->postJson('/api/v1/guest')->assertCreated()
            ->assertJsonPath('user.name', 'ضيف')
            ->assertJsonPath('user.role', 'owner')
            ->assertJsonPath('user.store.is_demo', true)
            ->assertJsonPath('user.store.has_access', true);

        return [$response->json('token'), Store::findOrFail($response->json('user.store.id'))];
    }

    private function asToken(string $token)
    {
        $this->app['auth']->forgetGuards();

        return $this->withToken($token);
    }

    public function test_a_guest_gets_a_store_that_looks_a_month_old(): void
    {
        $catalogBefore = CatalogProduct::count();
        [$token, $store] = $this->guest();

        // The whole shared catalog is on the shelf, at the prices real shops charge.
        $products = Product::query()->forStore($store->id)->get()->keyBy('barcode');
        $this->assertCount(30, $products);
        $real = Product::query()->forStore($this->shop->id)->where('name', 'صنف 7')->firstOrFail();
        $this->assertSame($real->selling_price, $products[$real->barcode]->selling_price);
        $this->assertSame('kg', Product::query()->forStore($store->id)->where('name', 'صنف 1')->value('unit'));
        $this->assertSame($catalogBefore, CatalogProduct::count());

        // The invariants the services keep: stock = Σ movements, debts = amount − payments − returns.
        $this->assertSame([], app(StockService::class)->drift($store->id));
        $this->assertSame(0, Product::query()->forStore($store->id)->where('current_stock', '<', 0)->count());
        foreach (Debt::query()->where('store_id', $store->id)->with('payments')->get() as $debt) {
            $paid = Money::sum($debt->payments->where('is_reversed', false)->pluck('amount'));
            $this->assertSame(Money::maxZero(Money::sub(Money::sub($debt->amount, $debt->return_credit), $paid)), Money::of($debt->remaining_amount));
        }
        foreach (Invoice::query()->where('store_id', $store->id)->with('items')->get() as $invoice) {
            $this->assertSame(Money::of($invoice->total_amount), Money::sub(Money::sum($invoice->items->pluck('total')), $invoice->discount_amount));
        }

        // A month of shop life.
        $this->assertGreaterThan(200, Invoice::where('store_id', $store->id)->count());
        $this->assertSame(10, Customer::where('store_id', $store->id)->count());
        $this->assertSame(4, Supplier::where('store_id', $store->id)->count());
        $this->assertTrue(Debt::where('store_id', $store->id)->where('remaining_amount', '>', 0)->exists());
        $this->assertSame(1, SaleReturn::where('store_id', $store->id)->count());
        $this->assertSame(1, PurchaseReturn::where('store_id', $store->id)->count());
        foreach (Supplier::where('store_id', $store->id)->get() as $supplier) {
            $this->assertGreaterThanOrEqual(0, Money::compare($supplier->balance(), '0'));
        }
        $this->assertTrue(Supplier::where('store_id', $store->id)->get()->contains(fn($s) => Money::isPositive($s->balance())));
        $this->assertLessThanOrEqual(now()->subDays(29), CarbonImmutable::parse(Invoice::where('store_id', $store->id)->min('created_at')));

        // Home has numbers: today's sales, the month, the running costs, the alerts.
        $today = $this->asToken($token)->getJson('/api/v1/dashboard?period=today')->assertOk();
        $this->assertTrue(Money::isPositive($today->json('data.sales.total')));
        $this->assertTrue(Money::isPositive($today->json('data.profit.obligations')));
        $this->asToken($token)->getJson('/api/v1/dashboard?period=this_month')->assertOk();
        $alerts = $this->asToken($token)->getJson('/api/v1/alerts')->assertOk()->assertJsonPath('data.subscription', null);
        $this->assertGreaterThan(0, $alerts->json('data.stock.low_count'));
        $this->asToken($token)->getJson('/api/v1/receiving-accounts')->assertOk()->assertJsonCount(3, 'data');
        $this->asToken($token)->getJson('/api/v1/obligations')->assertOk()->assertJsonCount(3, 'data');
        $this->asToken($token)->getJson('/api/v1/me')->assertOk()->assertJsonPath('user.store.is_demo', true);
    }

    public function test_with_a_full_catalog_only_a_few_items_run_low(): void
    {
        // Production's size (about 400 catalog items, 2026-11-29), with and without cartons.
        for ($n = 31; $n <= 400; $n++) {
            $barcode = $this->ean('729' . sprintf('%09d', 4000 + $n));
            $catalog = CatalogProduct::create(['barcode' => $barcode, 'name' => "صنف {$n}", 'unit' => $n % 25 === 0 ? 'kg' : 'piece']);
            $this->makeProduct($this->shop, [
                'barcode' => $barcode,
                'unit' => $catalog->unit,
                'catalog_product_id' => $catalog->id,
                'selling_price' => (string) (1 + $n % 30),
                'cost_price' => (string) (0.8 + $n % 30 * 0.8),
            ] + ($n % 3 === 0 ? ['pack_size' => [6, 12, 24][$n % 9 / 3], 'pack_price' => (string) ((1 + $n % 30) * 10)] : []));
        }

        [$token, $store] = $this->guest();
        $this->assertSame(400, Product::query()->forStore($store->id)->count());
        $this->assertSame([], app(StockService::class)->drift($store->id));

        // The few popular items left low on purpose show; the shelf is not a wall of warnings.
        $low = $this->asToken($token)->getJson('/api/v1/alerts')->assertOk()->json('data.stock.low_count');
        $this->assertGreaterThanOrEqual(3, $low);
        $this->assertLessThanOrEqual(12, $low);
    }

    public function test_the_guest_can_sell_and_add_but_never_writes_to_the_shared_catalog(): void
    {
        [$token, $store] = $this->guest();
        $product = Product::query()->forStore($store->id)->where('current_stock', '>', 2)->where('unit', 'piece')->firstOrFail();

        $this->asToken($token)->postJson('/api/v1/sales', [
            'items' => [['product_id' => $product->id, 'quantity' => 1]],
            'paid_amount' => $product->selling_price,
            'payment_method' => 'cash',
        ], $this->idem())->assertCreated();

        $before = CatalogProduct::count();
        $this->asToken($token)->postJson('/api/v1/products', [
            'name' => 'اسم كتبه ضيف',
            'barcode' => $this->ean('729000099999'),
            'selling_price' => '4.00',
            'current_stock' => 3,
        ])->assertCreated()->assertJsonPath('data.catalog_product_id', null);
        $this->assertSame($before, CatalogProduct::count());
    }

    public function test_real_shop_features_wait_until_the_guest_creates_a_store(): void
    {
        [$token] = $this->guest();

        foreach ([
            ['postJson', '/api/v1/invitations', ['name' => 'موظف', 'phone' => '0599888777', 'role' => 'employee']],
            ['patchJson', '/api/v1/me/phone', ['phone' => '0599888777']],
            ['patchJson', '/api/v1/me/password', ['current_password' => 'x', 'password' => 'secret123', 'password_confirmation' => 'secret123']],
            ['postJson', '/api/v1/support-tickets', ['subject' => 'x', 'message' => 'y']],
            ['postJson', '/api/v1/me/deletion', []],
            ['postJson', '/api/v1/subscription/orders', []],
        ] as [$method, $uri, $body]) {
            $this->asToken($token)->{$method}($uri, $body)->assertForbidden()->assertJsonPath('code', 'GUEST_MODE');
        }
    }

    public function test_leaving_deletes_the_sample_store_and_the_prune_clears_old_ones(): void
    {
        [$token, $store] = $this->guest();
        $this->asToken($token)->postJson('/api/v1/logout')->assertOk();
        $this->assertNull(Store::find($store->id));
        $this->assertSame(0, Product::where('store_id', $store->id)->count());
        $this->assertNotNull(Store::find($this->shop->id));

        [, $old] = $this->guest();
        $this->travel(config('hisbah.demo.hours') - 1)->hours();
        [, $fresh] = $this->guest();
        $this->travel(2)->hours();

        $this->artisan('hisbah:prune-demo-stores')->assertSuccessful();
        $this->assertNull(Store::find($old->id));
        $this->assertNotNull(Store::find($fresh->id));
        $this->assertNotNull(Store::find($this->shop->id));
        $this->assertSame(1, User::where('store_id', $this->shop->id)->count());
    }

    public function test_the_platform_admin_never_counts_sample_stores(): void
    {
        $admin = User::where('store_id', $this->shop->id)->firstOrFail();
        $admin->forceFill(['is_platform_admin' => true])->save();
        $this->guest();

        $this->app['auth']->forgetGuards();
        $this->actingAs($admin, 'sanctum');
        $this->getJson('/api/v1/admin/overview')->assertOk()
            ->assertJsonPath('data.stores.total', 1)
            ->assertJsonPath('data.guests.active', 1)
            ->assertJsonPath('data.products.store_rows', 26);
        $this->getJson('/api/v1/admin/stores')->assertOk()->assertJsonCount(1, 'data');
        $this->getJson('/api/v1/admin/suppliers')->assertOk()->assertJsonCount(0, 'data');
        $catalog = CatalogProduct::where('name', 'صنف 7')->firstOrFail();
        $this->getJson("/api/v1/admin/catalog-products/{$catalog->id}")->assertOk()
            ->assertJsonPath('data.stores_count', 1)->assertJsonCount(1, 'data.offers');
    }

    public function test_guest_stores_are_capped(): void
    {
        config(['hisbah.demo.max_active' => 1]);
        $this->guest();
        $this->postJson('/api/v1/guest')->assertStatus(503)->assertJsonPath('code', 'GUEST_BUSY');
        $this->assertSame(1, Store::where('is_demo', true)->count());
        $this->assertSame(0, app(DemoStoreService::class)->prune());
    }
}
