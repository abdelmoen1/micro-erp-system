<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\Product;
use App\Models\ProductBarcode;
use App\Models\Store;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** Extra barcodes: every flavour of an item rings up as the one product (price, stock, invoice line). */
class ProductBarcodeTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private const ORIGINAL = '5053990101573';
    private const SOUR_CREAM = '5053990101597';
    private const PAPRIKA = '5053990101580';

    private Store $store;
    private User $owner;
    private Product $pringles;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store);
        $this->pringles = $this->makeProduct($this->store, ['name' => 'برنجلز 165غ', 'barcode' => self::ORIGINAL, 'selling_price' => '9.00', 'current_stock' => 30]);
    }

    private function add(string $barcode, ?User $user = null, ?Product $product = null)
    {
        return $this->actingAs($user ?? $this->owner, 'sanctum')
            ->postJson('/api/v1/products/' . ($product ?? $this->pringles)->id . '/barcodes', ['barcode' => $barcode]);
    }

    public function test_a_flavour_barcode_finds_the_same_product_everywhere(): void
    {
        $this->add(' ' . self::SOUR_CREAM . ' ')
            ->assertCreated()
            ->assertJsonPath('product.id', $this->pringles->id)
            ->assertJsonPath('product.barcode', self::ORIGINAL)
            ->assertJsonPath('product.barcodes', [self::SOUR_CREAM]);
        $this->add(self::PAPRIKA)->assertCreated()->assertJsonPath('product.barcodes', [self::SOUR_CREAM, self::PAPRIKA]);

        $api = $this->actingAs($this->owner, 'sanctum');
        $api->getJson('/api/v1/products/lookup?barcode=' . self::SOUR_CREAM)
            ->assertOk()->assertJsonPath('data.id', $this->pringles->id)->assertJsonPath('data.selling_price', '9.00');
        $api->getJson('/api/v1/products/catalog-lookup?barcode=' . self::PAPRIKA)
            ->assertOk()->assertJsonPath('data.product.id', $this->pringles->id);
        $api->getJson('/api/v1/products?search=' . self::PAPRIKA)
            ->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.barcodes', [self::SOUR_CREAM, self::PAPRIKA]);
        $api->getJson('/api/v1/products/' . $this->pringles->id)->assertOk()->assertJsonPath('data.barcodes', [self::SOUR_CREAM, self::PAPRIKA]);

        $this->assertSame(2, AuditLog::where('action', 'product.barcode_added')->count());
    }

    public function test_a_delivery_of_a_flavour_adds_to_the_one_product(): void
    {
        $this->add(self::SOUR_CREAM)->assertCreated();

        $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/purchases', [
            'supplier_name' => 'شركة الأمل',
            'lines' => [['barcode' => self::SOUR_CREAM, 'cartons' => 2, 'pack_size' => 12, 'buy_price' => '84.00']],
        ], $this->idem())->assertCreated();

        $this->assertSame(1, Product::count());
        $this->assertSame('54.000', $this->pringles->fresh()->current_stock);
    }

    public function test_the_phone_sync_carries_the_extra_barcodes_and_sees_the_change(): void
    {
        $before = $this->pringles->updated_at;
        $this->travel(1)->minutes();
        $this->add(self::SOUR_CREAM)->assertCreated();
        $this->assertTrue($this->pringles->fresh()->updated_at->gt($before), 'phones fetch products changed since their last sync');

        $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/sync/bootstrap?entity=products')
            ->assertOk()->assertJsonPath('data.0.barcodes', [self::SOUR_CREAM]);
    }

    public function test_a_barcode_belongs_to_one_product_in_the_store(): void
    {
        $cola = $this->makeProduct($this->store, ['name' => 'كولا', 'barcode' => '6251234567890']);

        $this->add('6251234567890')->assertUnprocessable()->assertJsonPath('errors.barcode.0', 'الباركود مستخدم للصنف «كولا» في متجرك.');
        $this->add(self::ORIGINAL)->assertUnprocessable()->assertJsonPath('errors.barcode.0', 'الباركود مستخدم للصنف «برنجلز 165غ» في متجرك.');
        $this->add(self::SOUR_CREAM)->assertCreated();
        $this->add(self::SOUR_CREAM, product: $cola)->assertUnprocessable()->assertJsonValidationErrors('barcode');

        // A new product or an edit cannot take a flavour barcode either.
        $api = $this->actingAs($this->owner, 'sanctum');
        $api->postJson('/api/v1/products', ['name' => 'شيبس', 'barcode' => self::SOUR_CREAM, 'selling_price' => '3.00', 'current_stock' => 1])
            ->assertUnprocessable()->assertJsonPath('errors.barcode.0', 'الباركود مستخدم للصنف «برنجلز 165غ» في متجرك.');
        $api->patchJson('/api/v1/products/' . $cola->id, ['barcode' => self::SOUR_CREAM])->assertUnprocessable();

        // Another store may use the same barcode for its own product.
        $other = $this->makeUser($this->makeStore('B'));
        $otherProduct = $this->makeProduct($other->store, ['barcode' => '6251234567807']);
        $this->add(self::SOUR_CREAM, $other, $otherProduct)->assertCreated();
        $this->actingAs($other, 'sanctum')->getJson('/api/v1/products/lookup?barcode=' . self::SOUR_CREAM)
            ->assertOk()->assertJsonPath('data.id', $otherProduct->id);
    }

    public function test_an_extra_barcode_can_become_the_main_one_and_be_removed(): void
    {
        $this->add(self::SOUR_CREAM)->assertCreated();
        $api = $this->actingAs($this->owner, 'sanctum');

        $api->patchJson('/api/v1/products/' . $this->pringles->id, ['barcode' => self::SOUR_CREAM])
            ->assertOk()->assertJsonPath('data.barcode', self::SOUR_CREAM)->assertJsonPath('data.barcodes', []);

        $this->add(self::PAPRIKA)->assertCreated();
        $api->deleteJson('/api/v1/products/' . $this->pringles->id . '/barcodes/' . self::PAPRIKA)
            ->assertOk()->assertJsonPath('product.barcodes', []);
        $api->getJson('/api/v1/products/lookup?barcode=' . self::PAPRIKA)->assertNotFound();
        $api->deleteJson('/api/v1/products/' . $this->pringles->id . '/barcodes/' . self::PAPRIKA)->assertNotFound();
    }

    public function test_only_the_owner_or_a_manager_of_the_store(): void
    {
        $employee = $this->makeUser($this->store, 'employee');
        $this->add(self::SOUR_CREAM, $employee)->assertForbidden();

        $stranger = $this->makeUser($this->makeStore('B'));
        $this->add(self::SOUR_CREAM, $stranger)->assertNotFound();

        $this->add('')->assertUnprocessable();
        $this->assertSame(0, ProductBarcode::count());
    }

    public function test_an_import_refuses_a_flavour_barcode(): void
    {
        $this->add(self::SOUR_CREAM)->assertCreated();
        $csv = "name,barcode,unit,selling_price,cost_price,current_stock,minimum_stock\nشيبس,"
            . self::SOUR_CREAM . ",piece,3.00,2.00,5,1\n";
        $file = \Illuminate\Http\UploadedFile::fake()->createWithContent('products.csv', $csv);

        $response = $this->actingAs($this->owner, 'sanctum')->post('/api/v1/products/import', ['file' => $file, 'dry_run' => 1], ['Accept' => 'application/json']);
        $this->assertStringContainsString('برنجلز 165غ', json_encode($response->json(), JSON_UNESCAPED_UNICODE));
        $this->assertSame(1, Product::count());
    }
}
