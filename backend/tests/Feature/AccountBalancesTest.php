<?php

namespace Tests\Feature;

use App\Models\ReceivingAccount;
use App\Models\Store;
use App\Models\Supplier;
use App\Models\SupplierPayment;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * 2026-11-30: each transfer account (PalPay, Jawwal Pay, Bank of Palestine) is a ledger. Sales and
 * repayments by transfer come in; a supplier paid from the account goes out and lowers its balance.
 * With two accounts of the same kind, the payment names which one.
 */
class AccountBalancesTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;
    private ReceivingAccount $palpayA;
    private ReceivingAccount $palpayB;
    private Supplier $supplier;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store);
        $this->palpayA = ReceivingAccount::create([
            'store_id' => $this->store->id, 'provider' => 'palpay', 'account_name' => 'حساب المحل', 'account_identifier' => '0599000001',
        ]);
        $this->palpayB = ReceivingAccount::create([
            'store_id' => $this->store->id, 'provider' => 'palpay', 'account_name' => 'حساب أبو أحمد', 'account_identifier' => '0599000002',
            'opening_balance' => '500.00',
        ]);

        // A delivery left on the supplier's account: 1,000 owed.
        $this->asOwner()->postJson('/api/v1/purchases', [
            'supplier_name' => 'شركة الأمل',
            'lines' => [['name' => 'رز', 'unit' => 'kg', 'quantity' => '100', 'buy_price' => '10.00', 'selling_price' => '12.00']],
        ], $this->idem())->assertCreated();
        $this->supplier = Supplier::firstOrFail();
    }

    private function asOwner()
    {
        return $this->actingAs($this->owner, 'sanctum');
    }

    private function sell(string $paid, ReceivingAccount $account)
    {
        $product = $this->makeProduct($this->store, ['selling_price' => $paid]);

        return $this->asOwner()->postJson('/api/v1/sales', [
            'items' => [['product_id' => $product->id, 'quantity' => 1]],
            'paid_amount' => $paid,
            'payment_method' => $account->provider,
            'receiving_account_id' => $account->id,
        ], $this->idem())->assertCreated();
    }

    private function paySupplier(string $amount, array $extra)
    {
        return $this->asOwner()->postJson(
            "/api/v1/suppliers/{$this->supplier->id}/payments",
            ['amount' => $amount, 'method' => 'palpay'] + $extra,
            $this->idem(),
        );
    }

    private function row(string $accountName): array
    {
        $rows = $this->asOwner()->getJson('/api/v1/receiving-accounts/summary')->assertOk()->json('data');

        return collect($rows)->firstWhere('account_name', $accountName);
    }

    public function test_money_in_and_out_give_each_account_its_balance_for_today_week_and_month(): void
    {
        $this->sell('300.00', $this->palpayA);
        $this->sell('50.00', $this->palpayA);
        $this->paySupplier('200.00', ['receiving_account_id' => $this->palpayA->id])->assertCreated();
        $this->paySupplier('100.00', ['receiving_account_id' => $this->palpayB->id])->assertCreated();

        $a = $this->row('حساب المحل');
        $this->assertSame('350.00', $a['total_in']);
        $this->assertSame('200.00', $a['total_out']);
        $this->assertSame('150.00', $a['balance']);
        foreach (['today', 'this_week', 'this_month'] as $period) {
            $this->assertSame(['in' => '350.00', 'out' => '200.00'], $a['periods'][$period]);
        }

        // The second PalPay account only lost what was paid from it, from what it started with.
        $b = $this->row('حساب أبو أحمد');
        $this->assertSame('400.00', $b['balance']);
        $this->assertSame(['in' => '0.00', 'out' => '100.00'], $b['periods']['today']);
    }

    public function test_the_account_shows_each_movement_and_the_supplier_payment_names_it(): void
    {
        $this->sell('300.00', $this->palpayA);
        $this->paySupplier('120.00', ['receiving_account_id' => $this->palpayA->id])->assertCreated();

        $data = $this->asOwner()->getJson("/api/v1/receiving-accounts/{$this->palpayA->id}/movements?period=today")
            ->assertOk()->json('data');
        $this->assertSame('300.00', $data['in']);
        $this->assertSame('120.00', $data['out']);
        $this->assertSame('180.00', $data['account']['balance']);
        $this->assertCount(2, $data['movements']);
        $out = collect($data['movements'])->firstWhere('kind', 'supplier_payment');
        $this->assertSame(['out', '120.00', 'شركة الأمل'], [$out['direction'], $out['amount'], $out['name']]);

        // The supplier's page says which account paid.
        $this->asOwner()->getJson("/api/v1/suppliers/{$this->supplier->id}")
            ->assertOk()
            ->assertJsonPath('data.payments.0.account.name', 'حساب المحل')
            ->assertJsonPath('data.payments.0.account.identifier', '0599000001');
    }

    public function test_a_voided_supplier_payment_goes_back_into_the_account(): void
    {
        $this->paySupplier('100.00', ['receiving_account_id' => $this->palpayB->id])->assertCreated();
        $this->assertSame('400.00', $this->row('حساب أبو أحمد')['balance']);

        $payment = SupplierPayment::query()->latest('id')->firstOrFail();
        $this->asOwner()->postJson(
            "/api/v1/suppliers/{$this->supplier->id}/payments/{$payment->id}/void",
            ['reason' => 'دفعة مكررة بالخطأ'],
            $this->idem(),
        )->assertOk();

        $this->assertSame('500.00', $this->row('حساب أبو أحمد')['balance']);
    }

    public function test_the_account_must_be_the_stores_and_of_the_same_kind(): void
    {
        $jawwal = ReceivingAccount::create([
            'store_id' => $this->store->id, 'provider' => 'jawwal_pay', 'account_name' => 'جوال', 'account_identifier' => '0599000003',
        ]);
        $this->paySupplier('10.00', ['receiving_account_id' => $jawwal->id])
            ->assertUnprocessable()->assertJsonValidationErrors(['receiving_account_id']);

        $other = ReceivingAccount::create([
            'store_id' => $this->makeStore('Other')->id, 'provider' => 'palpay', 'account_name' => 'غريب', 'account_identifier' => '0599000004',
        ]);
        $this->paySupplier('10.00', ['receiving_account_id' => $other->id])
            ->assertUnprocessable()->assertJsonValidationErrors(['receiving_account_id']);
        $this->asOwner()->getJson("/api/v1/receiving-accounts/{$other->id}/movements")->assertNotFound();

        $this->assertDatabaseCount('supplier_payments', 0);
    }

    public function test_the_opening_balance_is_set_by_the_owner_and_employees_see_no_balances(): void
    {
        $this->asOwner()->patchJson("/api/v1/receiving-accounts/{$this->palpayA->id}", ['opening_balance' => '75.50'])
            ->assertOk()->assertJsonPath('data.opening_balance', '75.50');
        $this->assertSame('75.50', $this->row('حساب المحل')['balance']);

        $this->asOwner()->patchJson("/api/v1/receiving-accounts/{$this->palpayA->id}", ['opening_balance' => '-1'])
            ->assertUnprocessable();

        $cashier = $this->makeUser($this->store, 'employee');
        $this->actingAs($cashier, 'sanctum')->getJson('/api/v1/receiving-accounts/summary')->assertForbidden();
        $this->actingAs($cashier, 'sanctum')->getJson("/api/v1/receiving-accounts/{$this->palpayA->id}/movements")->assertForbidden();
    }
}
