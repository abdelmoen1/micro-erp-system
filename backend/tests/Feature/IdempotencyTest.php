<?php

namespace Tests\Feature;

use App\Models\Debt;
use App\Models\IdempotencyKey;
use App\Models\Invoice;
use App\Models\InvoiceItem;
use App\Models\Payment;
use App\Models\Product;
use App\Models\PurchaseInvoice;
use App\Models\PurchaseReturn;
use App\Models\SaleReturn;
use App\Models\Supplier;
use App\Models\SupplierPayment;
use App\Models\StockMovement;
use App\Models\Store;
use App\Models\SyncConflict;
use App\Models\ReceivingAccount;
use App\Models\SuspendedInvoice;
use App\Models\User;
use App\Services\IdempotencyService;
use App\Services\SaleService;
use App\Services\SuspendedSaleService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Str;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * US-0101 — duplicate-safe financial writes (regression for DEF-02).
 */
class IdempotencyTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    /** Every financial route. A new financial endpoint must be added here and to scenario(). */
    private const FINANCIAL_ROUTES = [
        'POST api/v1/payments',
        'POST api/v1/payments/{payment}/reverse',
        'POST api/v1/payment-groups/{paymentGroupId}/reverse',
        'POST api/v1/customers/{customer}/debts/pay-all',
        'POST api/v1/debts',
        'POST api/v1/sales',
        'POST api/v1/sales/{invoice}/void',
        'POST api/v1/invoices/{invoice}/void',
        'POST api/v1/sales/{invoice}/returns',
        'POST api/v1/invoices/{invoice}/returns',
        'POST api/v1/stock-adjustments',
        'POST api/v1/sync/conflicts/{conflict}/resolve',
        'POST api/v1/purchases',
        'POST api/v1/purchases/{purchaseInvoice}/returns',
        'POST api/v1/suppliers/{supplier}/payments',
        'POST api/v1/suspended-invoices',
        'POST api/v1/suspended-invoices/{invoice}/confirm',
        'POST api/v1/suspended-invoices/{invoice}/close',
        'POST api/v1/purchases/{purchaseInvoice}/void',
        'POST api/v1/returns/purchases/{purchaseReturn}/void',
        'POST api/v1/returns/sales/{saleReturn}/void',
        'POST api/v1/suppliers/{supplier}/payments/{payment}/void',
        'POST api/v1/stock-movements/{movement}/reverse',
        'POST api/v1/stock-counts',
        'POST api/v1/stock-counts/{stockCount}/lines',
        'POST api/v1/stock-counts/{stockCount}/close',
    ];

    private Store $store;
    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store, 'owner');
    }

    /** TC-0101-01: an identical replay creates one record and returns the same response. */
    public function test_replay_returns_the_first_response_and_writes_once(): void
    {
        $debt = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store))->debt;
        $key = $this->idem();
        $body = ['debt_id' => $debt->id, 'amount' => '40.00', 'method' => 'cash'];

        $first = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/payments', $body, $key)->assertCreated();
        $second = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/payments', $body, $key)->assertCreated();

        $this->assertSame($first->getContent(), $second->getContent());
        $second->assertHeader('Idempotent-Replay', 'true');
        $first->assertHeaderMissing('Idempotent-Replay');
        $this->assertSame(1, Payment::count());
        $this->assertDatabaseHas('debts', ['id' => $debt->id, 'remaining_amount' => '60.00']);
    }

    /** TC-0101-02: the same key with a different body is rejected and writes nothing. */
    public function test_key_reuse_with_a_different_body_is_a_conflict(): void
    {
        $debt = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store))->debt;
        $key = $this->idem();

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/payments', ['debt_id' => $debt->id, 'amount' => '40.00', 'method' => 'cash'], $key)
            ->assertCreated();
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/payments', ['debt_id' => $debt->id, 'amount' => '50.00', 'method' => 'cash'], $key)
            ->assertStatus(409)
            ->assertJsonPath('code', 'IDEMPOTENCY_KEY_REUSED');

        $this->assertSame(1, Payment::count());
    }

    /** TC-0101-03: every financial endpoint requires a key. */
    #[DataProvider('financialScenarios')]
    public function test_missing_key_is_rejected_with_428(string $scenario): void
    {
        [$method, $uri, $body, $effect] = $this->scenario($scenario);
        $before = $effect();

        $this->actingAs($this->owner, 'sanctum')->json($method, $uri, $body)
            ->assertStatus(428)
            ->assertJsonPath('code', 'IDEMPOTENCY_KEY_REQUIRED');

        $this->assertSame($before, $effect());
    }

    public function test_malformed_key_is_rejected(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/debts', [], ['Idempotency-Key' => 'not-a-uuid'])
            ->assertUnprocessable()
            ->assertJsonPath('code', 'IDEMPOTENCY_KEY_INVALID');
    }

    /**
     * TC-0101-04: two concurrent requests with the same key. The race is simulated:
     * the second request does not see the first one's key at lookup time, executes,
     * then hits the unique (store_id, key) constraint. Its whole transaction rolls back
     * and it replays the winner's response.
     */
    public function test_concurrent_duplicate_produces_one_record(): void
    {
        $debt = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store))->debt;
        $headers = $this->idem();
        $body = ['debt_id' => $debt->id, 'amount' => '40.00', 'method' => 'cash'];

        $first = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/payments', $body, $headers)->assertCreated();

        $this->app->instance(IdempotencyService::class, new class extends IdempotencyService {
            private bool $blind = true;

            protected function find(int $storeId, string $key): ?IdempotencyKey
            {
                if ($this->blind) {
                    $this->blind = false;

                    return null;
                }

                return parent::find($storeId, $key);
            }
        });

        $second = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/payments', $body, $headers)->assertCreated();

        $this->assertSame($first->getContent(), $second->getContent());
        $second->assertHeader('Idempotent-Replay', 'true');
        $this->assertSame(1, Payment::count());
        $this->assertDatabaseHas('debts', ['id' => $debt->id, 'remaining_amount' => '60.00']);
    }

    /** TC-0101-05: a failed business transaction does not persist the key; a retry runs normally. */
    public function test_failed_request_does_not_store_the_key(): void
    {
        $debt = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store))->debt;
        $key = $this->idem();

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/payments', ['debt_id' => $debt->id, 'amount' => '500.00', 'method' => 'cash'], $key)
            ->assertUnprocessable();
        $this->assertSame(0, IdempotencyKey::count());

        Route::middleware(['api', 'auth:sanctum', 'store', 'idempotent'])
            ->post('/api/v1/_test/half-write', function () use ($debt) {
                $debt->payments()->create(['amount' => '1.00', 'method' => 'cash', 'paid_at' => now()]);
                throw new \RuntimeException('boom after a write');
            });
        $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/_test/half-write', [], $this->idem())->assertStatus(500);
        $this->assertSame(0, Payment::count(), 'A write before the failure must be rolled back.');
        $this->assertSame(0, IdempotencyKey::count());

        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/payments', ['debt_id' => $debt->id, 'amount' => '100.00', 'method' => 'cash'], $key)
            ->assertCreated();
        $this->assertSame(1, Payment::count());
    }

    /** TC-0101-06: the same key in two stores gives each store its own result. */
    public function test_keys_are_scoped_per_store(): void
    {
        $otherStore = $this->makeStore('Other');
        $otherOwner = $this->makeUser($otherStore, 'owner');
        $key = $this->idem();

        $a = $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/debts', ['customer_id' => $this->makeCustomer($this->store)->id, 'amount' => '10.00'], $key)
            ->assertCreated();
        $b = $this->actingAs($otherOwner, 'sanctum')
            ->postJson('/api/v1/debts', ['customer_id' => $this->makeCustomer($otherStore)->id, 'amount' => '10.00'], $key)
            ->assertCreated();

        $b->assertHeaderMissing('Idempotent-Replay');
        $this->assertNotSame($a->json('data.id'), $b->json('data.id'));
        $this->assertSame(2, Debt::count());
    }

    /** TC-0101-07: replaying any financial endpoint has exactly one business effect. */
    #[DataProvider('financialScenarios')]
    public function test_replay_on_every_financial_endpoint_has_one_effect(string $scenario): void
    {
        [$method, $uri, $body, $effect] = $this->scenario($scenario);
        $before = $effect();
        $key = $this->idem();

        $first = $this->actingAs($this->owner, 'sanctum')->json($method, $uri, $body, $key);
        $this->assertTrue($first->isSuccessful(), "{$scenario}: " . $first->getContent());
        $afterFirst = $effect();
        $this->assertNotSame($before, $afterFirst, "{$scenario}: the first call must have an effect");

        $second = $this->actingAs($this->owner, 'sanctum')->json($method, $uri, $body, $key);
        $second->assertHeader('Idempotent-Replay', 'true');
        $this->assertSame($first->getContent(), $second->getContent());
        $this->assertSame($afterFirst, $effect(), "{$scenario}: the replay must not have a second effect");
    }

    /** DoD guard: the scenario list and the routes carrying the middleware stay in sync. */
    public function test_every_financial_route_is_protected_and_covered(): void
    {
        $protected = collect(Route::getRoutes()->getRoutes())
            ->filter(fn($route) => in_array('idempotent', $route->gatherMiddleware(), true))
            ->flatMap(fn($route) => collect($route->methods())
                ->reject(fn($m) => $m === 'HEAD')
                ->map(fn($m) => "{$m} {$route->uri()}"))
            ->sort()->values()->all();

        $expected = collect(self::FINANCIAL_ROUTES)->sort()->values()->all();

        $this->assertSame($expected, $protected);
        $this->assertCount(count(self::FINANCIAL_ROUTES), self::financialScenarios());
    }

    public static function financialScenarios(): array
    {
        return [
            'record payment' => ['payment'],
            'reverse payment' => ['reverse-payment'],
            'reverse payment group' => ['reverse-group'],
            'pay all' => ['pay-all'],
            'opening debt' => ['opening-debt'],
            'sale' => ['sale'],
            'void sale' => ['void'],
            'void sale via the invoices alias' => ['void-alias'],
            'sale return' => ['return'],
            'sale return via the invoices alias' => ['return-alias'],
            'stock adjustment' => ['stock-adjustment'],
            'resolve a held offline payment' => ['resolve-sync-conflict'],
            'goods from a supplier' => ['purchase'],
            'goods back to a supplier' => ['purchase-return'],
            'payment to a supplier' => ['supplier-payment'],
            'suspend a transfer sale' => ['suspend-sale'],
            'confirm a transfer sale' => ['confirm-suspended-sale'],
            'close a suspended sale' => ['close-suspended-sale'],
            'void a supplier invoice' => ['void-purchase'],
            'cancel a return to a supplier' => ['void-purchase-return'],
            'cancel a customer return' => ['void-sale-return'],
            'void a supplier payment' => ['void-supplier-payment'],
            'reverse a stock adjustment' => ['reverse-movement'],
            'start a full count' => ['start-stock-count'],
            'count a product' => ['count-product'],
            'close a full count' => ['close-stock-count'],
        ];
    }

    /**
     * @return array{0:string,1:string,2:array,3:\Closure():string}
     */
    private function scenario(string $name): array
    {
        $customer = $this->makeCustomer($this->store);
        $debt = $this->makeCreditInvoice($this->store, $customer)->debt;

        $state = fn() => json_encode([
            'payments' => Payment::count(),
            'reversed' => Payment::where('is_reversed', true)->count(),
            'debts' => Debt::count(),
            'invoices' => Invoice::count(),
            'statuses' => Invoice::orderBy('id')->pluck('status')->all(),
            'debt_statuses' => Debt::orderBy('id')->pluck('status')->all(),
            'remaining' => Debt::orderBy('id')->pluck('remaining_amount')->map(fn($v) => (string) $v)->all(),
            'movements' => StockMovement::count(),
            'stock' => Product::orderBy('id')->pluck('current_stock')->all(),
            'returns' => SaleReturn::count(),
            'returned' => InvoiceItem::orderBy('id')->pluck('returned_quantity')->map(fn($v) => (string) $v)->all(),
            'purchases' => PurchaseInvoice::count(),
            'supplier_payments' => SupplierPayment::count(),
            'purchase_returns' => PurchaseReturn::count(),
            'suspended_invoices' => SuspendedInvoice::count(),
            'suspended_statuses' => SuspendedInvoice::orderBy('id')->pluck('status')->all(),
            'reservation_statuses' => \App\Models\InventoryReservation::orderBy('id')->pluck('status')->all(),
            'stock_counts' => \App\Models\StockCount::orderBy('id')->pluck('status')->all(),
            'voided' => [
                SaleReturn::whereNotNull('voided_at')->count(),
                PurchaseReturn::whereNotNull('voided_at')->count(),
                PurchaseInvoice::whereNotNull('voided_at')->count(),
                SupplierPayment::whereNotNull('voided_at')->count(),
            ],
        ]);

        return match ($name) {
            'payment' => ['POST', '/api/v1/payments', ['debt_id' => $debt->id, 'amount' => '25.00', 'method' => 'cash'], $state],
            'reverse-payment' => (function () use ($debt, $state) {
                $payment = $debt->payments()->create(['amount' => '30.00', 'method' => 'cash', 'paid_at' => now()]);
                $debt->update(['remaining_amount' => '70.00', 'status' => 'partially_paid']);

                return ['POST', "/api/v1/payments/{$payment->id}/reverse", ['reason' => 'Entered twice'], $state];
            })(),
            'reverse-group' => (function () use ($debt, $state) {
                $group = (string) Str::uuid();
                $debt->payments()->create(['amount' => '100.00', 'method' => 'cash', 'paid_at' => now(), 'payment_group_id' => $group]);
                $debt->update(['remaining_amount' => '0.00', 'status' => 'paid']);

                return ['POST', "/api/v1/payment-groups/{$group}/reverse", ['reason' => 'Wrong customer'], $state];
            })(),
            'pay-all' => ['POST', "/api/v1/customers/{$customer->id}/debts/pay-all", ['method' => 'cash'], $state],
            'opening-debt' => ['POST', '/api/v1/debts', ['customer_id' => $customer->id, 'amount' => '75.50'], $state],
            'sale' => ['POST', '/api/v1/sales', [
                'customer_id' => $customer->id,
                'paid_amount' => '5.00',
                'payment_method' => 'cash',
                'items' => [['product_id' => $this->makeProduct($this->store)->id, 'quantity' => 2]],
            ], $state],
            'void', 'void-alias' => (function () use ($name, $customer, $state) {
                $sale = app(SaleService::class)->create($this->owner, [
                    'customer_id' => $customer->id,
                    'paid_amount' => '0',
                    'items' => [['product_id' => $this->makeProduct($this->store)->id, 'quantity' => 3]],
                ])['invoice'];
                $path = $name === 'void' ? 'sales' : 'invoices';

                return ['POST', "/api/v1/{$path}/{$sale->id}/void", ['reason' => 'Rang up twice'], $state];
            })(),
            'return', 'return-alias' => (function () use ($name, $customer, $state) {
                $sale = app(SaleService::class)->create($this->owner, [
                    'customer_id' => $customer->id,
                    'paid_amount' => '0',
                    'items' => [['product_id' => $this->makeProduct($this->store)->id, 'quantity' => 3]],
                ])['invoice'];
                $path = $name === 'return' ? 'sales' : 'invoices';

                return ['POST', "/api/v1/{$path}/{$sale->id}/returns", [
                    'items' => [['invoice_item_id' => $sale->items->first()->id, 'quantity' => 1]],
                    'reason' => 'Damaged box',
                ], $state];
            })(),
            'stock-adjustment' => ['POST', '/api/v1/stock-adjustments', [
                'product_id' => $this->makeProduct($this->store)->id,
                'quantity' => -3,
                'reason' => 'Shelf count',
            ], $state],
            'purchase' => ['POST', '/api/v1/purchases', [
                'supplier_name' => 'شركة الأمل',
                'paid_amount' => '10.00',
                'method' => 'cash',
                'lines' => [['name' => 'كولا', 'barcode' => '6251234567890', 'cartons' => 2, 'pack_size' => 24, 'buy_price' => '60.00', 'selling_price' => '3.50']],
            ], $state],
            'purchase-return' => (function () use ($state) {
                $supplier = Supplier::create(['store_id' => $this->store->id, 'name' => 'شركة الأمل']);
                $product = $this->makeProduct($this->store, ['current_stock' => 10]);
                $invoice = $supplier->invoices()->create(['store_id' => $this->store->id, 'total' => '100.00']);
                $item = $invoice->items()->create(['product_id' => $product->id, 'quantity' => 10, 'buy_price' => '10.00', 'line_total' => '100.00']);

                return ['POST', "/api/v1/purchases/{$invoice->id}/returns", ['items' => [['purchase_item_id' => $item->id, 'quantity' => 2]], 'reason' => 'تالف'], $state];
            })(),
            'supplier-payment' => (function () use ($state) {
                $supplier = Supplier::create(['store_id' => $this->store->id, 'name' => 'شركة الأمل']);
                $product = $this->makeProduct($this->store);
                $invoice = $supplier->invoices()->create(['store_id' => $this->store->id, 'total' => '100.00']);
                $invoice->items()->create(['product_id' => $product->id, 'quantity' => 1, 'buy_price' => '100.00', 'line_total' => '100.00']);

                return ['POST', "/api/v1/suppliers/{$supplier->id}/payments", ['amount' => '40.00', 'method' => 'palpay'], $state];
            })(),
            'void-purchase', 'void-purchase-return', 'void-supplier-payment' => (function () use ($name, $state) {
                $supplier = Supplier::create(['store_id' => $this->store->id, 'name' => 'شركة الأمل']);
                // PurchaseService::record audits as the signed-in user.
                $this->actingAs($this->owner, 'sanctum');
                $invoice = app(\App\Services\PurchaseService::class)->record($this->owner, [
                    'supplier_id' => $supplier->id,
                    'paid_amount' => '20.00',
                    'method' => 'cash',
                    'lines' => [['name' => 'كولا', 'unit' => 'piece', 'cartons' => 1, 'pack_size' => 10, 'buy_price' => '50.00', 'selling_price' => '6.00']],
                ]);

                return match ($name) {
                    'void-purchase' => ['POST', "/api/v1/purchases/{$invoice->id}/void", ['reason' => 'مكررة'], $state],
                    'void-supplier-payment' => ['POST', "/api/v1/suppliers/{$supplier->id}/payments/{$invoice->payments->first()->id}/void", ['reason' => 'خطأ'], $state],
                    'void-purchase-return' => (function () use ($invoice, $state) {
                        $return = app(\App\Services\PurchaseReturnService::class)->create($this->owner, $invoice, [
                            ['purchase_item_id' => $invoice->items->first()->id, 'quantity' => 2],
                        ], 'تالف');

                        return ['POST', "/api/v1/returns/purchases/{$return->id}/void", ['reason' => 'لم يُرجع'], $state];
                    })(),
                };
            })(),
            'void-sale-return' => (function () use ($customer, $state) {
                $sale = app(SaleService::class)->create($this->owner, [
                    'customer_id' => $customer->id,
                    'paid_amount' => '0',
                    'items' => [['product_id' => $this->makeProduct($this->store)->id, 'quantity' => 3]],
                ])['invoice'];
                $return = app(\App\Services\ReturnService::class)->create($this->owner, $sale, [
                    ['invoice_item_id' => $sale->items->first()->id, 'quantity' => 1],
                ], 'Damaged');

                return ['POST', "/api/v1/returns/sales/{$return->id}/void", ['reason' => 'Entered by mistake'], $state];
            })(),
            'reverse-movement' => (function () use ($state) {
                $product = $this->makeProduct($this->store, ['current_stock' => 10]);
                $movement = app(\App\Services\StockService::class)->move($product, StockMovement::TYPE_ADJUSTMENT_IN, 4, $this->owner, 'جرد');

                return ['POST', "/api/v1/stock-movements/{$movement->id}/reverse", ['reason' => 'رقم خاطئ'], $state];
            })(),
            'start-stock-count' => ['POST', '/api/v1/stock-counts', ['kind' => 'catch_up'], $state],
            'count-product', 'close-stock-count' => (function () use ($name, $state) {
                $product = $this->makeProduct($this->store, ['current_stock' => 10]);
                $this->actingAs($this->owner, 'sanctum');
                $count = app(\App\Services\StockCountService::class)->start($this->owner, 'catch_up');
                if ($name === 'count-product') {
                    return ['POST', "/api/v1/stock-counts/{$count->id}/lines", ['product_id' => $product->id, 'counted' => 6], $state];
                }
                app(\App\Services\StockCountService::class)->record($this->owner, $count, $product->id, '6');

                return ['POST', "/api/v1/stock-counts/{$count->id}/close", ['settlement' => 'sales'], $state];
            })(),
            'suspend-sale' => (function () use ($state) {
                $product = $this->makeProduct($this->store, ['current_stock' => 5, 'selling_price' => '10.00', 'unit' => 'piece']);
                $account = ReceivingAccount::create([
                    'store_id' => $this->store->id,
                    'provider' => 'palpay',
                    'account_name' => 'Test',
                    'account_identifier' => '0599463694',
                    'active' => true,
                ]);
                return ['POST', '/api/v1/suspended-invoices', [
                    'items' => [['product_id' => $product->id, 'quantity' => 1]],
                    'payment_method' => 'palpay',
                    'receiving_account_id' => $account->id,
                ], $state];
            })(),
            'confirm-suspended-sale' => (function () use ($state) {
                $product = $this->makeProduct($this->store, ['current_stock' => 5, 'selling_price' => '10.00', 'unit' => 'piece']);
                $account = ReceivingAccount::create([
                    'store_id' => $this->store->id,
                    'provider' => 'jawwal_pay',
                    'account_name' => 'Test',
                    'account_identifier' => '0592288354',
                    'active' => true,
                ]);
                $suspended = app(SuspendedSaleService::class)->suspend($this->owner, [
                    'items' => [['product_id' => $product->id, 'quantity' => 1]],
                    'payment_method' => 'jawwal_pay',
                    'receiving_account_id' => $account->id,
                ]);
                return ['POST', "/api/v1/suspended-invoices/{$suspended->id}/confirm", [], $state];
            })(),
            'close-suspended-sale' => (function () use ($state) {
                $product = $this->makeProduct($this->store, ['current_stock' => 5, 'selling_price' => '10.00', 'unit' => 'piece']);
                $account = ReceivingAccount::create([
                    'store_id' => $this->store->id,
                    'provider' => 'bank_of_palestine',
                    'account_name' => 'Test',
                    'account_identifier' => '0593898334',
                    'active' => true,
                ]);
                $suspended = app(SuspendedSaleService::class)->suspend($this->owner, [
                    'items' => [['product_id' => $product->id, 'quantity' => 1]],
                    'payment_method' => 'bank_of_palestine',
                    'receiving_account_id' => $account->id,
                ]);
                return ['POST', "/api/v1/suspended-invoices/{$suspended->id}/close", ['status' => 'rejected', 'reason' => 'Rejected'], $state];
            })(),
            'resolve-sync-conflict' => (function () use ($customer, $state) {
                $conflict = SyncConflict::create([
                    'store_id' => $this->store->id,
                    'client_transaction_id' => (string) Str::uuid(),
                    'type' => 'payment',
                    'kind' => SyncConflict::KIND_CONFLICT,
                    'customer_id' => $customer->id,
                    'amount' => '30.00',
                    'payload' => ['payload' => ['customer_id' => $customer->id, 'amount' => '30.00', 'method' => 'cash']],
                    'reason' => 'PAYMENT_EXCEEDS_REMAINING',
                ]);

                return ['POST', "/api/v1/sync/conflicts/{$conflict->id}/resolve", ['resolution' => 'applied'], $state];
            })(),
        };
    }
}
