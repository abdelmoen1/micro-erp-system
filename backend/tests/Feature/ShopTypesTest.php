<?php

namespace Tests\Feature;

use App\Models\Product;
use App\Models\ProductBatch;
use App\Models\Store;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** 2.0: the kind of shop, a clothing model's sizes and colours, and expiry dates. */
class ShopTypesTest extends TestCase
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

    public function test_the_owner_picks_the_kind_of_shop_at_sign_up_and_may_change_it(): void
    {
        $registered = $this->postJson('/api/v1/register', [
            'store_name' => 'صيدلية الشفاء',
            'owner_name' => 'أحمد',
            'owner_phone' => '0599000077',
            'business_type' => 'pharmacy',
            'password' => 'password',
            'password_confirmation' => 'password',
        ])->assertCreated()->assertJsonPath('user.store.business_type', 'pharmacy');

        $token = $registered->json('token');
        $this->withToken($token)->patchJson('/api/v1/my-store', ['business_type' => 'clothing'])
            ->assertOk()->assertJsonPath('store.business_type', 'clothing');
        $this->withToken($token)->patchJson('/api/v1/my-store', ['business_type' => 'bakery'])
            ->assertUnprocessable()->assertJsonValidationErrors('business_type');

        // Older apps send no kind: a grocery, as before.
        $this->flushHeaders();
        $this->app['auth']->forgetGuards();
        $this->postJson('/api/v1/register', [
            'store_name' => 'بقالة', 'owner_name' => 'سامي', 'owner_phone' => '0599000078',
            'password' => 'password', 'password_confirmation' => 'password',
        ])->assertCreated()->assertJsonPath('user.store.business_type', 'grocery');
    }

    public function test_a_cashier_cannot_change_the_kind_of_shop(): void
    {
        $cashier = $this->makeUser($this->store, 'employee');
        $this->actingAs($cashier, 'sanctum')->patchJson('/api/v1/my-store', ['business_type' => 'pharmacy'])->assertForbidden();
    }

    public function test_sizes_and_colours_become_their_own_products_of_one_model(): void
    {
        $shirt = $this->makeProduct($this->store, ['name' => 'قميص كتان', 'selling_price' => '60.00', 'cost_price' => '35.00', 'current_stock' => 4]);
        $api = $this->actingAs($this->owner, 'sanctum');

        $api->postJson("/api/v1/products/{$shirt->id}/variants", ['sizes' => ['M', 'L'], 'colors' => ['أزرق', 'أبيض']])
            ->assertCreated()->assertJsonCount(4, 'data');

        $shirt->refresh();
        $this->assertSame('قميص كتان M أزرق', $shirt->name);
        $this->assertSame('4', (string) (int) $shirt->current_stock, 'the first size keeps the stock it had');
        $group = Product::query()->where('variant_of', $shirt->id)->orderBy('id')->get();
        $this->assertSame(['قميص كتان M أبيض', 'قميص كتان L أزرق', 'قميص كتان L أبيض'], $group->pluck('name')->all());
        $this->assertTrue($group->every(fn(Product $p) => (string) $p->selling_price === '60.00' && (float) $p->current_stock === 0.0));

        // Adding a size later adds only what is missing; the name of the model is kept.
        $api->postJson("/api/v1/products/{$group[1]->id}/variants", ['sizes' => ['M', 'XL'], 'colors' => ['أزرق']])
            ->assertCreated()->assertJsonCount(5, 'data');
        $this->assertDatabaseHas('products', ['name' => 'قميص كتان XL أزرق', 'variant_of' => $shirt->id, 'size' => 'XL']);

        $api->getJson("/api/v1/products/{$group[0]->id}/variants")->assertOk()->assertJsonCount(5, 'data')
            ->assertJsonPath('data.0.group_id', $shirt->id)->assertJsonPath('data.0.size', 'M');
    }

    public function test_only_owner_or_manager_adds_sizes_and_never_to_weighed_goods(): void
    {
        $shirt = $this->makeProduct($this->store, ['name' => 'بنطلون']);
        $cashier = $this->makeUser($this->store, 'employee');
        $this->actingAs($cashier, 'sanctum')->postJson("/api/v1/products/{$shirt->id}/variants", ['sizes' => ['30']])->assertForbidden();

        $rice = $this->makeProduct($this->store, ['name' => 'رز', 'unit' => 'kg']);
        $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/products/{$rice->id}/variants", ['sizes' => ['1']])
            ->assertStatus(409)->assertJsonPath('code', 'VARIANTS_PIECES_ONLY');
    }

    public function test_the_shelf_belongs_to_the_batches_that_expire_last(): void
    {
        CarbonImmutable::setTestNow('2027-01-10 10:00:00');
        $panadol = $this->makeProduct($this->store, ['name' => 'بنادول 500', 'current_stock' => 15]);
        $panadol->update(['generic_name' => 'باراسيتامول']);
        $api = $this->actingAs($this->owner, 'sanctum');

        $api->postJson("/api/v1/products/{$panadol->id}/batches", ['expiry_date' => '2027-02-01', 'quantity' => 10])->assertCreated();
        $api->postJson("/api/v1/products/{$panadol->id}/batches", ['expiry_date' => '2028-06-01', 'quantity' => 10])->assertCreated();

        // 20 came in, 15 are left: the 5 sold were from the batch that expires first.
        $api->getJson("/api/v1/products/{$panadol->id}/batches")->assertOk()
            ->assertJsonPath('data.0.expiry_date', '2027-02-01')
            ->assertJsonPath('data.0.remaining', '5')
            ->assertJsonPath('data.0.days_left', 22)
            ->assertJsonPath('data.1.remaining', '10');

        $api->getJson('/api/v1/products/expiring?days=30')->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.product.id', $panadol->id)->assertJsonPath('data.0.remaining', '5');

        // Search finds the medicine by its active ingredient.
        $api->getJson('/api/v1/products?search=باراسيتامول')->assertOk()->assertJsonPath('data.0.id', $panadol->id)
            ->assertJsonPath('data.0.generic_name', 'باراسيتامول');

        // Once those 5 are sold, nothing of the near batch is left on the shelf.
        $panadol->update(['current_stock' => 10]);
        $api->getJson('/api/v1/products/expiring?days=30')->assertOk()->assertJsonCount(0, 'data');
        CarbonImmutable::setTestNow();
    }

    public function test_goods_received_with_an_expiry_date_start_a_batch_and_a_void_takes_it_back(): void
    {
        $product = $this->makeProduct($this->store, ['name' => 'أموكسيل', 'current_stock' => 0]);
        $invoice = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/purchases', [
            'supplier_name' => 'مستودع الأدوية',
            'lines' => [['product_id' => $product->id, 'cartons' => 2, 'pack_size' => 1, 'buy_price' => '12.00', 'expiry_date' => '2027-09-30']],
        ], ['Idempotency-Key' => (string) \Illuminate\Support\Str::uuid()])->assertCreated();

        $batch = ProductBatch::query()->where('product_id', $product->id)->sole();
        $this->assertSame('2027-09-30', $batch->expiry_date->toDateString());
        $this->assertSame(2.0, (float) $batch->quantity);

        $id = $invoice->json('data.id') ?? $invoice->json('purchase.id') ?? $invoice->json('invoice.id');
        $this->assertNotNull($id);
        $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/purchases/{$id}/void", ['reason' => 'خطأ'], ['Idempotency-Key' => (string) \Illuminate\Support\Str::uuid()])->assertOk();
        $this->assertSame(0, ProductBatch::query()->where('product_id', $product->id)->count());
    }

    public function test_another_stores_product_has_no_batches_or_variants_for_me(): void
    {
        $other = $this->makeStore('Other');
        $theirs = $this->makeProduct($other, ['name' => 'Theirs']);
        $api = $this->actingAs($this->owner, 'sanctum');
        $api->getJson("/api/v1/products/{$theirs->id}/batches")->assertNotFound();
        $api->postJson("/api/v1/products/{$theirs->id}/variants", ['sizes' => ['M']])->assertNotFound();
        $api->postJson("/api/v1/products/{$theirs->id}/batches", ['expiry_date' => '2027-01-01', 'quantity' => 1])->assertNotFound();
    }
}
