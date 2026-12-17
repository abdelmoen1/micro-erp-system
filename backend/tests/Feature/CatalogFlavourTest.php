<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\CatalogProduct;
use App\Models\Product;
use App\Models\ProductBarcode;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * Flavours in the shared catalog: the platform admin groups an item's flavours once, and every shop
 * sells them as one product (one price, one stock), without touching what a shop set up itself.
 */
class CatalogFlavourTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private const ORIGINAL = '5053990101573';
    private const PAPRIKA = '5053990101580';
    private const ONION = '5053990101597';

    private User $admin;
    private CatalogProduct $pringles;

    protected function setUp(): void
    {
        parent::setUp();
        $this->admin = User::factory()->create(['store_id' => null, 'role' => 'owner']);
        $this->admin->forceFill(['is_platform_admin' => true])->save();
        $this->pringles = CatalogProduct::create(['barcode' => self::ORIGINAL, 'name' => 'برنجلز صغير', 'unit' => 'piece']);
    }

    private function addFlavour(string $barcode, ?CatalogProduct $main = null)
    {
        return $this->actingAs($this->admin, 'sanctum')
            ->postJson('/api/v1/admin/catalog-products/' . ($main ?? $this->pringles)->id . '/flavours', ['barcode' => $barcode]);
    }

    private function shopSelling(string $barcode, ?CatalogProduct $item = null, string $store = 'A'): Product
    {
        return $this->makeProduct($this->makeStore($store), ['name' => 'برنجلز', 'barcode' => $barcode, 'catalog_product_id' => ($item ?? $this->pringles)->id, 'selling_price' => '5.00']);
    }

    private function extras(Product $product): array
    {
        return $product->barcodes()->orderBy('barcode')->pluck('barcode')->all();
    }

    public function test_a_new_flavour_rings_up_as_the_shops_product(): void
    {
        $sold = $this->shopSelling(self::ORIGINAL);
        $before = $sold->updated_at;
        $this->travel(1)->minutes();

        $this->addFlavour(' ' . self::PAPRIKA . ' ')
            ->assertCreated()
            ->assertJsonPath('data.barcode', self::PAPRIKA)
            ->assertJsonPath('data.name', 'برنجلز صغير')
            ->assertJsonPath('products_updated', 1);

        $flavour = CatalogProduct::where('barcode', self::PAPRIKA)->sole();
        $this->assertSame($this->pringles->id, $flavour->flavour_of_id);
        $this->assertSame([self::PAPRIKA], $this->extras($sold));
        $this->assertSame($this->pringles->id, ProductBarcode::sole()->catalog_product_id, 'marked as given by the catalog');
        $this->assertTrue($sold->fresh()->updated_at->gt($before), 'phones pick the barcode up on their next sync');

        $owner = $this->makeUser($sold->store);
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/products/lookup?barcode=' . self::PAPRIKA)
            ->assertOk()->assertJsonPath('data.id', $sold->id)->assertJsonPath('data.selling_price', '5.00');
        $this->assertSame(1, AuditLog::where('action', 'platform.catalog_flavour_added')->count());
    }

    public function test_a_shop_that_adds_any_flavour_gets_the_whole_group(): void
    {
        $this->addFlavour(self::PAPRIKA)->assertCreated();
        $this->addFlavour(self::ONION)->assertCreated();
        $owner = $this->makeUser($this->makeStore('B'));
        $api = $this->actingAs($owner, 'sanctum');

        // Scanning a flavour before adding it shows the group's name.
        $api->getJson('/api/v1/products/catalog-lookup?barcode=' . self::ONION)
            ->assertOk()->assertJsonPath('data.product', null)
            ->assertJsonPath('data.catalog_product.id', $this->pringles->id)
            ->assertJsonPath('data.catalog_product.name', 'برنجلز صغير');

        $id = $api->postJson('/api/v1/products', [
            'name' => 'برنجلز', 'barcode' => self::ONION, 'unit' => 'piece', 'selling_price' => '6.00', 'cost_price' => '4.00', 'current_stock' => 12,
        ])->assertCreated()->json('product.id');

        $product = Product::find($id);
        $this->assertSame($this->pringles->id, $product->catalog_product_id, 'linked to the group, not the flavour');
        $this->assertSame([self::ORIGINAL, self::PAPRIKA], $this->extras($product));
        $api->getJson('/api/v1/products/lookup?barcode=' . self::ORIGINAL)->assertOk()->assertJsonPath('data.id', $id);
        // One product, one stock.
        $this->assertSame(1, Product::where('store_id', $owner->store_id)->count());
    }

    public function test_a_catalog_item_joins_with_its_shops_and_their_own_products_stay_apart(): void
    {
        $paprika = CatalogProduct::create(['barcode' => self::PAPRIKA, 'name' => 'برنجلز بابريكا', 'unit' => 'piece']);
        // Shop A sells both as separate products; shop B only paprika.
        $aOriginal = $this->shopSelling(self::ORIGINAL, store: 'A');
        $aPaprika = $this->makeProduct($aOriginal->store, ['name' => 'بابريكا', 'barcode' => self::PAPRIKA, 'catalog_product_id' => $paprika->id]);
        $bPaprika = $this->shopSelling(self::PAPRIKA, $paprika, 'B');

        $this->addFlavour(self::PAPRIKA)->assertCreated()->assertJsonPath('products_updated', 1);

        $this->assertSame($this->pringles->id, $paprika->fresh()->flavour_of_id);
        $this->assertSame([], $this->extras($aOriginal), 'paprika is already its own product in shop A');
        $this->assertSame([], $this->extras($aPaprika));
        $this->assertSame([self::ORIGINAL], $this->extras($bPaprika), 'shop B now rings the original up as its paprika product');
        $this->assertSame($paprika->id, $aPaprika->fresh()->catalog_product_id, 'shop links are kept');
    }

    public function test_a_main_item_brings_its_flavours_along(): void
    {
        $other = CatalogProduct::create(['barcode' => self::PAPRIKA, 'name' => 'بابريكا', 'unit' => 'piece']);
        $this->addFlavour(self::ONION, $other)->assertCreated();

        $this->addFlavour(self::PAPRIKA)->assertCreated();

        $this->assertSame(2, CatalogProduct::where('flavour_of_id', $this->pringles->id)->count());
        $this->assertSame(0, CatalogProduct::where('flavour_of_id', $other->id)->count(), 'one level deep');
    }

    public function test_a_flavour_of_another_group_or_the_item_itself_is_refused(): void
    {
        $other = CatalogProduct::create(['barcode' => '6291041500213', 'name' => 'شيبس', 'unit' => 'piece']);
        $this->addFlavour(self::PAPRIKA, $other)->assertCreated();

        $this->addFlavour(self::PAPRIKA)->assertUnprocessable()->assertJsonValidationErrors('barcode');
        $this->addFlavour(self::ORIGINAL)->assertUnprocessable()->assertJsonValidationErrors('barcode');
        $this->addFlavour('12345')->assertUnprocessable()->assertJsonValidationErrors('barcode');
        $this->addFlavour(self::ONION)->assertCreated();
        $this->addFlavour(self::ONION)->assertUnprocessable()->assertJsonValidationErrors('barcode');
    }

    public function test_ungrouping_takes_back_only_what_the_catalog_gave(): void
    {
        $sold = $this->shopSelling(self::ORIGINAL);
        $this->addFlavour(self::PAPRIKA)->assertCreated();
        // The shop added another flavour by itself.
        $sold->barcodes()->create(['store_id' => $sold->store_id, 'barcode' => self::ONION]);
        $flavour = CatalogProduct::where('barcode', self::PAPRIKA)->sole();

        $this->actingAs($this->admin, 'sanctum')
            ->deleteJson('/api/v1/admin/catalog-products/' . $this->pringles->id . '/flavours/' . $flavour->id)
            ->assertOk()->assertJsonPath('products_updated', 1);

        $this->assertNull($flavour->fresh()->flavour_of_id);
        $this->assertSame([self::ONION], $this->extras($sold));
        $this->assertSame(1, AuditLog::where('action', 'platform.catalog_flavour_removed')->count());

        // Not a flavour of this item.
        $this->actingAs($this->admin, 'sanctum')
            ->deleteJson('/api/v1/admin/catalog-products/' . $this->pringles->id . '/flavours/' . $flavour->id)
            ->assertNotFound();
    }

    public function test_the_admin_list_shows_groups_and_finds_them_by_a_flavour(): void
    {
        $this->addFlavour(self::PAPRIKA)->assertCreated();
        $api = $this->actingAs($this->admin, 'sanctum');

        $api->getJson('/api/v1/admin/catalog-products')
            ->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $this->pringles->id)
            ->assertJsonPath('data.0.flavours_count', 1);
        $api->getJson('/api/v1/admin/catalog-products?search=' . self::PAPRIKA)
            ->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $this->pringles->id);
        $api->getJson('/api/v1/admin/catalog-products/' . $this->pringles->id)
            ->assertOk()->assertJsonPath('data.flavours.0.barcode', self::PAPRIKA)->assertJsonPath('data.flavour_of', null);

        $flavour = CatalogProduct::where('barcode', self::PAPRIKA)->sole();
        $api->getJson('/api/v1/admin/catalog-products/' . $flavour->id)
            ->assertOk()->assertJsonPath('data.flavour_of.id', $this->pringles->id);
    }

    public function test_a_flavour_without_a_photo_shows_the_groups(): void
    {
        $this->pringles->update(['image_updated_at' => now()]);
        $paprika = CatalogProduct::create(['barcode' => self::PAPRIKA, 'name' => 'بابريكا', 'unit' => 'piece']);
        $shop = $this->shopSelling(self::PAPRIKA, $paprika, 'B');
        $this->shopSelling(self::ORIGINAL, store: 'B2');
        $this->addFlavour(self::PAPRIKA)->assertCreated();

        $this->actingAs($this->makeUser($shop->store), 'sanctum')->getJson('/api/v1/products/' . $shop->id)
            ->assertOk()->assertJsonPath('data.image_url', $this->pringles->fresh()->imageUrl());
    }

    public function test_only_the_platform_admin_groups_flavours(): void
    {
        $owner = $this->makeUser($this->makeStore());
        $this->actingAs($owner, 'sanctum')
            ->postJson('/api/v1/admin/catalog-products/' . $this->pringles->id . '/flavours', ['barcode' => self::PAPRIKA])
            ->assertForbidden();
        $this->assertSame(1, CatalogProduct::count());
    }
}
