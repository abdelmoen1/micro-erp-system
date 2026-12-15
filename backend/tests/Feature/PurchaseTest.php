<?php

namespace Tests\Feature;

use App\Models\Product;
use App\Models\Store;
use App\Models\Supplier;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use ReflectionMethod;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** «تسجيل بضاعة»: a supplier invoice adds stock, and what is left stays on the supplier's account. */
class PurchaseTest extends TestCase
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

    private function delivery(array $overrides = []): array
    {
        return $overrides + [
            'supplier_name' => 'شركة الأمل',
            'paid_amount' => '400.00',
            'method' => 'cash',
            'lines' => [
                ['name' => 'كولا علبة', 'barcode' => '6251234567890', 'unit' => 'piece', 'cartons' => 4, 'pack_size' => 24, 'buy_price' => '60.00', 'selling_price' => '3.50'],
                ['name' => 'حليب 1 لتر', 'barcode' => '6251234567807', 'unit' => 'piece', 'cartons' => 3, 'pack_size' => 12, 'buy_price' => '66.00', 'selling_price' => '6.50'],
                ['name' => 'لوز نيء', 'unit' => 'kg', 'quantity' => '10', 'buy_price' => '28.00', 'selling_price' => '40.00'],
            ],
        ];
    }

    private function deliver(array $body, ?User $user = null)
    {
        return $this->actingAs($user ?? $this->owner, 'sanctum')->postJson('/api/v1/purchases', $body, $this->idem());
    }

    public function test_the_total_comes_from_the_lines_and_stock_and_cost_follow(): void
    {
        $this->deliver($this->delivery())
            ->assertCreated()
            ->assertJsonPath('data.total', '718.00')
            ->assertJsonPath('data.paid', '400.00')
            ->assertJsonPath('data.remaining', '318.00')
            ->assertJsonPath('data.lines', 3);

        $cola = Product::where('name', 'كولا علبة')->firstOrFail();
        $this->assertSame('96.000', $cola->current_stock);
        $this->assertSame('2.50', $cola->cost_price);
        $this->assertSame(24, $cola->pack_size);
        $this->assertSame('84.00', $cola->pack_price);
        $this->assertSame('purchase', $cola->movements()->latest('id')->first()->type);

        $almond = Product::where('name', 'لوز نيء')->firstOrFail();
        $this->assertSame('10.000', $almond->current_stock);
        $this->assertSame('28.00', $almond->cost_price);
        $this->assertNull($almond->pack_size);
        $this->assertNull($almond->barcode);
    }

    public function test_the_total_ignores_anything_the_client_sends(): void
    {
        $this->deliver($this->delivery(['total' => '1.00']))->assertCreated()->assertJsonPath('data.total', '718.00');
    }

    public function test_an_existing_product_gets_the_stock_and_new_prices_found_by_barcode(): void
    {
        $this->deliver($this->delivery())->assertCreated();

        $this->deliver([
            'supplier_name' => 'شركة الأمل',
            'lines' => [['barcode' => '6251234567890', 'cartons' => 1, 'pack_size' => 24, 'buy_price' => '72.00']],
        ])->assertCreated()->assertJsonPath('data.remaining', '72.00');

        $cola = Product::where('barcode', '6251234567890')->firstOrFail();
        $this->assertSame('120.000', $cola->current_stock);
        $this->assertSame('3.00', $cola->cost_price);
        $this->assertSame('3.50', $cola->selling_price);
        $this->assertSame(1, Supplier::count());
    }

    public function test_paying_more_than_the_total_changes_nothing(): void
    {
        $this->deliver($this->delivery(['paid_amount' => '718.01']))->assertUnprocessable()->assertJsonValidationErrors('paid_amount');

        $this->assertSame(0, Product::count());
        $this->assertSame(0, Supplier::count());
    }

    public function test_a_new_carton_needs_a_barcode_and_a_weighed_item_refuses_one(): void
    {
        $this->deliver([
            'supplier_name' => 'شركة الأمل',
            'lines' => [
                ['name' => 'كولا', 'unit' => 'piece', 'cartons' => 1, 'pack_size' => 24, 'buy_price' => '60.00', 'selling_price' => '3.50'],
                ['name' => 'لوز', 'barcode' => '6251234567890', 'unit' => 'kg', 'quantity' => '2', 'buy_price' => '28.00', 'selling_price' => '40.00'],
            ],
        ])->assertUnprocessable()->assertJsonValidationErrors(['lines.0.barcode', 'lines.1.barcode']);
    }

    /** A distributor's big case (طرد): cases of cartons of pieces, priced per case; stock in pieces. */
    public function test_goods_by_the_case_count_every_piece_and_cost_their_share_of_the_case_price(): void
    {
        $id = $this->deliver(['supplier_name' => 'موزع الشوكولاتة', 'lines' => [[
            'name' => 'شوكولاتة جالكسي', 'barcode' => '6251234567890', 'unit' => 'piece',
            'cases' => 2, 'case_size' => 12, 'cartons' => 3, 'pack_size' => 24, 'loose_pieces' => 5,
            'case_price' => '600.00', 'selling_price' => '3.00',
        ]]])
            ->assertCreated()
            // (2 × 12 + 3) cartons × 24 + 5 = 653 pieces at 600 / 288 a piece.
            ->assertJsonPath('data.total', '1360.42')
            ->json('data.id');

        $product = Product::where('barcode', '6251234567890')->firstOrFail();
        $this->assertSame('653.000', $product->current_stock);
        $this->assertSame(12, $product->case_size);
        $this->assertSame('2.08', $product->cost_price);

        $line = $this->actingAs($this->owner, 'sanctum')->getJson("/api/v1/purchases/{$id}")->assertOk()->json('data.items.0');
        $this->assertSame(27, $line['cartons'], 'every carton, those in the cases too');
        $this->assertSame(2, $line['cases']);
        $this->assertSame(12, $line['case_size']);
        $this->assertSame('600.00', $line['case_price']);
        $this->assertSame('50.00', $line['buy_price'], 'one carton is a twelfth of the case');

        // The next delivery knows the product: by the carton only, the case size stays on it.
        $this->deliver(['supplier_name' => 'موزع الشوكولاتة', 'lines' => [['barcode' => '6251234567890', 'cartons' => 1, 'pack_size' => 24, 'buy_price' => '50.00']]])
            ->assertCreated()->assertJsonPath('data.total', '50.00');
        $this->assertSame(12, $product->fresh()->case_size);
        $this->actingAs($this->owner, 'sanctum')->getJson("/api/v1/products/{$product->id}")->assertJsonPath('data.case_size', 12);
    }

    public function test_a_case_needs_its_size_and_a_case_price_needs_cases(): void
    {
        $line = ['name' => 'شوكولاتة', 'barcode' => '6251234567890', 'unit' => 'piece', 'cartons' => 1, 'pack_size' => 24, 'selling_price' => '3.00'];

        $this->deliver(['supplier_name' => 'موزع', 'lines' => [$line + ['cases' => 2, 'buy_price' => '50.00']]])
            ->assertUnprocessable()->assertJsonValidationErrors('lines.0.case_size');
        $this->deliver(['supplier_name' => 'موزع', 'lines' => [$line + ['case_size' => 12, 'case_price' => '600.00']]])
            ->assertUnprocessable()->assertJsonValidationErrors('lines.0.case_price');
        $this->deliver(['supplier_name' => 'موزع', 'lines' => [$line + ['cases' => 1, 'case_size' => 1, 'case_price' => '600.00']]])
            ->assertUnprocessable()->assertJsonValidationErrors('lines.0.case_size');
        $this->deliver(['supplier_name' => 'موزع', 'lines' => [$line]])
            ->assertUnprocessable()->assertJsonValidationErrors('lines.0.buy_price');
    }

    public function test_the_wholesale_carton_price_is_saved_and_must_beat_the_piece_price(): void
    {
        $line = ['name' => 'كولا', 'barcode' => '6251234567890', 'unit' => 'piece', 'cartons' => 1, 'pack_size' => 24, 'buy_price' => '60.00', 'selling_price' => '3.50'];

        $this->deliver(['supplier_name' => 'تاجر', 'lines' => [$line + ['carton_price' => '3.00']]])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('lines.0.carton_price');

        $this->deliver(['supplier_name' => 'تاجر', 'lines' => [$line + ['carton_price' => '72.00']]])->assertCreated();
        $this->assertSame('72.00', Product::where('name', 'كولا')->firstOrFail()->pack_price);
    }

    public function test_a_new_line_needs_its_name_and_quantities(): void
    {
        $this->deliver([
            'supplier_name' => 'شركة الأمل',
            'lines' => [
                ['unit' => 'piece', 'buy_price' => '10.00'],
                ['name' => 'لوز', 'unit' => 'kg', 'buy_price' => '10.00', 'selling_price' => '12.00'],
            ],
        ])->assertUnprocessable()->assertJsonValidationErrors([
            'lines.0.name',
            'lines.0.selling_price',
            'lines.0.cartons',
            'lines.0.pack_size',
            'lines.1.quantity',
        ]);
    }

    public function test_the_supplier_is_required(): void
    {
        $body = $this->delivery();
        unset($body['supplier_name']);

        $this->deliver($body)->assertUnprocessable()->assertJsonValidationErrors('supplier_name');
    }

    public function test_a_payment_goes_to_the_supplier_and_lowers_the_total_owed(): void
    {
        $this->deliver($this->delivery())->assertCreated();
        $supplier = Supplier::firstOrFail();
        $owner = $this->actingAs($this->owner, 'sanctum');

        $owner->getJson('/api/v1/suppliers')->assertOk()->assertJsonPath('data.0.balance', '318.00');
        $owner->getJson("/api/v1/suppliers/{$supplier->id}")
            ->assertOk()
            ->assertJsonPath('data.balance', '318.00')
            ->assertJsonCount(3, 'data.products')
            ->assertJsonFragment(['name' => 'كولا علبة', 'unit' => 'piece', 'total' => '240.00'])
            ->assertJsonCount(1, 'data.payments')
            ->assertJsonPath('data.payments.0.amount', '400.00');

        $owner->postJson("/api/v1/suppliers/{$supplier->id}/payments", ['amount' => '118.00', 'method' => 'palpay'], $this->idem())
            ->assertCreated()
            ->assertJsonPath('data.balance', '200.00');

        $owner->getJson("/api/v1/suppliers/{$supplier->id}")
            ->assertJsonPath('data.balance', '200.00')
            ->assertJsonPath('data.payments.0.amount', '118.00')
            ->assertJsonPath('data.payments.0.method', 'palpay');

        $owner->postJson("/api/v1/suppliers/{$supplier->id}/payments", ['amount' => '200.01', 'method' => 'cash'], $this->idem())
            ->assertUnprocessable()
            ->assertJsonValidationErrors('amount');
    }

    public function test_a_product_opens_its_invoices_only(): void
    {
        $this->deliver($this->delivery())->assertCreated();
        $this->deliver(['supplier_name' => 'شركة الأمل', 'lines' => [['barcode' => '6251234567890', 'cartons' => 1, 'pack_size' => 24, 'buy_price' => '60.00']]])->assertCreated();

        $supplier = Supplier::firstOrFail();
        $cola = Product::where('name', 'كولا علبة')->firstOrFail();

        $this->actingAs($this->owner, 'sanctum')
            ->getJson("/api/v1/suppliers/{$supplier->id}/products/{$cola->id}")
            ->assertOk()
            ->assertJsonCount(2, 'data.invoices')
            ->assertJsonPath('data.invoices.1.cartons', 4)
            ->assertJsonPath('data.invoices.1.pack_size', 24)
            ->assertJsonPath('data.invoices.1.quantity', '96')
            ->assertJsonPath('data.invoices.1.buy_price', '60.00')
            ->assertJsonPath('data.invoices.1.total', '240.00')
            ->assertJsonMissingPath('data.payments')
            ->assertJsonMissingPath('data.balance');
    }

    public function test_older_payments_are_spread_over_the_lines_oldest_first(): void
    {
        $this->deliver($this->delivery(['paid_amount' => '0']))->assertCreated();
        $supplier = Supplier::firstOrFail();
        $invoice = $supplier->invoices()->firstOrFail();
        foreach (['300.00', '150.00'] as $amount) {
            $supplier->payments()->create(['store_id' => $this->store->id, 'purchase_invoice_id' => $invoice->id, 'amount' => $amount, 'method' => 'cash']);
        }

        $migration = require database_path('migrations/2026_10_31_000001_add_product_to_supplier_payments.php');
        (new ReflectionMethod($migration, 'spread'))->invoke($migration, $supplier->id);

        $this->assertSame('268.00', $supplier->balance());
        $this->assertSame(0, $supplier->payments()->whereNull('product_id')->count());
    }

    public function test_money_paid_with_a_delivery_from_an_older_app_lowers_what_is_owed(): void
    {
        $this->deliver($this->delivery())->assertCreated();

        $this->assertSame('318.00', Supplier::firstOrFail()->balance());
    }

    public function test_a_retry_with_the_same_key_counts_once(): void
    {
        $key = $this->idem();
        $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/purchases', $this->delivery(), $key)->assertCreated();
        $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/purchases', $this->delivery(), $key)->assertCreated();

        $this->assertSame('96.000', Product::where('name', 'كولا علبة')->firstOrFail()->current_stock);
    }

    public function test_employees_and_other_stores_cannot_reach_it(): void
    {
        $this->deliver($this->delivery())->assertCreated();
        $supplier = Supplier::firstOrFail();

        $employee = $this->makeUser($this->store, 'employee');
        $this->deliver($this->delivery(), $employee)->assertForbidden();
        $this->actingAs($employee, 'sanctum')->getJson('/api/v1/suppliers')->assertForbidden();

        $other = $this->makeUser($this->makeStore('Other'));
        $this->actingAs($other, 'sanctum')->getJson("/api/v1/suppliers/{$supplier->id}")->assertNotFound();
        $this->actingAs($other, 'sanctum')->getJson('/api/v1/suppliers')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_the_platform_admin_issues_a_code_that_works_for_sign_up(): void
    {
        config(['services.sms.driver' => 'log']);
        $admin = $this->makeUser($this->store, 'owner', ['is_platform_admin' => true]);

        $code = $this->actingAs($admin, 'sanctum')
            ->postJson('/api/v1/admin/otp-codes', ['phone' => '0599123456', 'purpose' => 'register'])
            ->assertCreated()
            ->json('data.code');

        $this->assertMatchesRegularExpression('/^\d{6}$/', $code);

        app(\App\Services\OtpService::class)->verify('0599123456', 'register', $code);
        $this->assertSame(1, \App\Models\PhoneOtp::whereNotNull('consumed_at')->count());

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/admin/otp-codes', ['phone' => '0599123456', 'purpose' => 'register'])
            ->assertForbidden();
    }
}
