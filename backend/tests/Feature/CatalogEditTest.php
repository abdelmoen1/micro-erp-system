<?php

namespace Tests\Feature;

use App\Http\Controllers\Api\Admin\CatalogEditController;
use App\Models\AuditLog;
use App\Models\CatalogImage;
use App\Models\CatalogProduct;
use App\Models\Product;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** The platform admin corrects a shared item's name and gives it a photo every store's app shows. */
class CatalogEditTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private const GTIN = '6291041500213';

    private User $admin;
    private CatalogProduct $item;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->create(['store_id' => null, 'role' => 'owner']);
        $this->admin->forceFill(['is_platform_admin' => true])->save();
        $this->item = CatalogProduct::create(['barcode' => self::GTIN, 'name' => 'Pringls 165g', 'unit' => 'piece']);
    }

    private function carry(string $storeName, string $productName): Product
    {
        return $this->makeProduct($this->makeStore($storeName), ['name' => $productName, 'barcode' => self::GTIN, 'catalog_product_id' => $this->item->id]);
    }

    /** A real 1x1 PNG. */
    private function png(): UploadedFile
    {
        return UploadedFile::fake()->createWithContent('pringles.png', base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=='
        ));
    }

    public function test_a_rename_follows_only_in_stores_that_kept_the_old_name(): void
    {
        $kept = $this->carry('A', 'Pringls 165g');
        $own = $this->carry('B', 'برنجلز أصلي');
        $before = $kept->updated_at;
        $this->travel(1)->minutes();

        $this->actingAs($this->admin, 'sanctum')->getJson('/api/v1/admin/catalog-products/' . $this->item->id)
            ->assertOk()->assertJsonPath('data.same_name_count', 1);

        $this->actingAs($this->admin, 'sanctum')
            ->patchJson('/api/v1/admin/catalog-products/' . $this->item->id, ['name' => ' Pringles 165g ', 'apply_to_stores' => true])
            ->assertOk()
            ->assertJsonPath('data.name', 'Pringles 165g')
            ->assertJsonPath('data.store_products_renamed', 1);

        $this->assertSame('Pringles 165g', $this->item->fresh()->name);
        $this->assertSame('Pringles 165g', $kept->fresh()->name);
        $this->assertTrue($kept->fresh()->updated_at->gt($before), 'phones fetch the new name on their next sync');
        $this->assertSame('برنجلز أصلي', $own->fresh()->name, 'a store that named it itself keeps its name');
        $this->assertSame(1, AuditLog::where('action', 'platform.catalog_renamed')->count());
    }

    public function test_a_rename_alone_leaves_every_store_name(): void
    {
        $kept = $this->carry('A', 'Pringls 165g');

        $this->actingAs($this->admin, 'sanctum')
            ->patchJson('/api/v1/admin/catalog-products/' . $this->item->id, ['name' => 'Pringles 165g'])
            ->assertOk()->assertJsonPath('data.store_products_renamed', 0);

        $this->assertSame('Pringls 165g', $kept->fresh()->name);
        // New stores scanning the barcode get the corrected name.
        $owner = $this->makeUser($this->makeStore('C'));
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/products/catalog-lookup?barcode=' . self::GTIN)
            ->assertOk()->assertJsonPath('data.catalog_product.name', 'Pringles 165g');
    }

    public function test_a_photo_reaches_the_stores_products_and_is_served_cached(): void
    {
        $product = $this->carry('A', 'Pringls 165g');
        $owner = $this->makeUser($product->store);
        $this->travel(1)->minutes();

        $url = $this->actingAs($this->admin, 'sanctum')
            ->post('/api/v1/admin/catalog-products/' . $this->item->id . '/image', ['image' => $this->png()], ['Accept' => 'application/json'])
            ->assertOk()
            ->json('data.image_url');
        $this->assertNotNull($url);
        $this->assertStringContainsString('/api/v1/public/catalog-images/' . $this->item->id . '?v=', $url);

        // The store's phone sees it on the product (lookup and the sync feed).
        $api = $this->actingAs($owner, 'sanctum');
        $api->getJson('/api/v1/products/lookup?barcode=' . self::GTIN)->assertOk()->assertJsonPath('data.image_url', $url);
        $api->getJson('/api/v1/sync/bootstrap?entity=products')->assertOk()->assertJsonPath('data.0.image_url', $url);

        // Anyone may load it; it is cached for a year and answers 304 to its ETag.
        app('auth')->forgetGuards();
        $image = $this->get(parse_url($url, PHP_URL_PATH) . '?' . parse_url($url, PHP_URL_QUERY));
        $image->assertOk()->assertHeader('Content-Type', 'image/png');
        $this->assertStringContainsString('max-age=31536000', $image->headers->get('Cache-Control'));
        $this->get(parse_url($url, PHP_URL_PATH), ['If-None-Match' => $image->headers->get('ETag')])->assertStatus(304);

        // Removed: the product loses it and the address is gone.
        $this->actingAs($this->admin, 'sanctum')->deleteJson('/api/v1/admin/catalog-products/' . $this->item->id . '/image')
            ->assertOk()->assertJsonPath('data.image_url', null);
        $this->assertSame(0, CatalogImage::count());
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/products/lookup?barcode=' . self::GTIN)->assertJsonPath('data.image_url', null);
        $this->get(parse_url($url, PHP_URL_PATH))->assertNotFound();
    }

    public function test_only_a_real_small_picture(): void
    {
        $api = $this->actingAs($this->admin, 'sanctum');
        $uri = '/api/v1/admin/catalog-products/' . $this->item->id . '/image';

        $api->post($uri, ['image' => UploadedFile::fake()->createWithContent('x.pdf', '%PDF-1.4')], ['Accept' => 'application/json'])
            ->assertUnprocessable()->assertJsonValidationErrors('image');
        // A real PNG padded past the limit (the browser shrinks photos before upload).
        $big = UploadedFile::fake()->createWithContent('big.png', $this->png()->get() . str_repeat("\0", (CatalogEditController::MAX_IMAGE_KB + 10) * 1024));
        $api->post($uri, ['image' => $big], ['Accept' => 'application/json'])
            ->assertUnprocessable()->assertJsonValidationErrors('image');
        $this->assertNull($this->item->fresh()->image_updated_at);
    }

    public function test_store_people_cannot_edit_the_catalog(): void
    {
        $owner = $this->makeUser($this->makeStore('A'));
        $this->actingAs($owner, 'sanctum')->patchJson('/api/v1/admin/catalog-products/' . $this->item->id, ['name' => 'x'])->assertForbidden();
        $this->actingAs($owner, 'sanctum')->post('/api/v1/admin/catalog-products/' . $this->item->id . '/image', ['image' => $this->png()], ['Accept' => 'application/json'])->assertForbidden();
        $this->assertSame('Pringls 165g', $this->item->fresh()->name);
    }

    public function test_the_admin_adds_an_item_no_shop_sells_yet(): void
    {
        $this->actingAs($this->admin, 'sanctum')
            ->postJson('/api/v1/admin/catalog-products', ['barcode' => ' 5053990101580 ', 'name' => ' برنجلز بابريكا '])
            ->assertCreated()
            ->assertJsonPath('data.barcode', '5053990101580')
            ->assertJsonPath('data.name', 'برنجلز بابريكا')
            ->assertJsonPath('data.unit', 'piece');

        $item = CatalogProduct::where('barcode', '5053990101580')->sole();
        $this->assertNull($item->created_by_store_id);
        $this->assertSame(1, AuditLog::where('action', 'platform.catalog_added')->count());

        // A shop scanning it gets the name ready.
        $owner = $this->makeUser($this->makeStore('A'));
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/products/catalog-lookup?barcode=5053990101580')
            ->assertOk()->assertJsonPath('data.product', null)->assertJsonPath('data.catalog_product.name', 'برنجلز بابريكا');
    }

    public function test_adding_refuses_a_known_or_local_barcode(): void
    {
        $api = $this->actingAs($this->admin, 'sanctum');
        $api->postJson('/api/v1/admin/catalog-products', ['barcode' => self::GTIN, 'name' => 'x'])
            ->assertUnprocessable()->assertJsonValidationErrors('barcode')->assertJsonPath('data.id', $this->item->id);
        $api->postJson('/api/v1/admin/catalog-products', ['barcode' => '12345', 'name' => 'x'])
            ->assertUnprocessable()->assertJsonValidationErrors('barcode');
        $api->postJson('/api/v1/admin/catalog-products', ['barcode' => '5053990101580'])
            ->assertUnprocessable()->assertJsonValidationErrors('name');
        $this->assertSame(1, CatalogProduct::count());

        $owner = $this->makeUser($this->makeStore('A'));
        $this->actingAs($owner, 'sanctum')->postJson('/api/v1/admin/catalog-products', ['barcode' => '5053990101580', 'name' => 'x'])
            ->assertForbidden();
    }
}
