<?php

namespace Tests\Feature;

use App\Models\Invoice;
use App\Models\ReceivingAccount;
use App\Models\Store;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * 2026-11-28: a transfer sale is final at the till (no suspended invoice waiting for the money);
 * the store's account it went to is kept on the sale, as it was named then.
 */
class TransferSaleAccountTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;
    private ReceivingAccount $palpay;

    protected function setUp(): void
    {
        parent::setUp();
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store);
        $this->palpay = ReceivingAccount::create([
            'store_id' => $this->store->id, 'provider' => 'palpay', 'account_name' => 'حساب المحل', 'account_identifier' => '0599000000',
        ]);
    }

    private function sell(array $extra)
    {
        $product = $this->makeProduct($this->store, ['selling_price' => '10.00']);

        return $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/sales', [
            'items' => [['product_id' => $product->id, 'quantity' => 1]],
            'paid_amount' => '10.00',
        ] + $extra, $this->idem());
    }

    public function test_a_transfer_sale_is_final_and_names_its_account(): void
    {
        $this->sell(['payment_method' => 'palpay', 'receiving_account_id' => $this->palpay->id])
            ->assertCreated()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.payment_method', 'palpay')
            ->assertJsonPath('data.receiving_account.name', 'حساب المحل')
            ->assertJsonPath('data.receiving_account.identifier', '0599000000');

        $invoice = Invoice::firstOrFail();
        $this->assertSame($this->palpay->id, $invoice->receiving_account_id);
        $this->assertDatabaseCount('suspended_invoices', 0);

        // Renamed later: the sale keeps the name it was made with.
        $this->palpay->update(['account_name' => 'اسم جديد']);
        $this->actingAs($this->owner, 'sanctum')->getJson("/api/v1/sales/{$invoice->id}")
            ->assertOk()->assertJsonPath('data.receiving_account.name', 'حساب المحل');
    }

    public function test_the_account_must_be_active_and_of_the_same_method(): void
    {
        $this->sell(['payment_method' => 'jawwal_pay', 'receiving_account_id' => $this->palpay->id])
            ->assertUnprocessable()->assertJsonValidationErrors(['receiving_account_id']);

        $this->palpay->update(['active' => false]);
        $this->sell(['payment_method' => 'palpay', 'receiving_account_id' => $this->palpay->id])
            ->assertUnprocessable()->assertJsonValidationErrors(['receiving_account_id']);

        $this->assertDatabaseCount('invoices', 0);
    }

    public function test_home_shows_where_the_days_money_went_by_method_and_account(): void
    {
        $this->sell(['payment_method' => 'cash'])->assertCreated();
        $this->sell(['payment_method' => 'palpay', 'receiving_account_id' => $this->palpay->id])->assertCreated();
        $this->sell(['payment_method' => 'palpay', 'receiving_account_id' => $this->palpay->id])->assertCreated();
        // An older app's transfer, with no account named.
        $this->sell(['payment_method' => 'jawwal_pay'])->assertCreated();

        $customer = $this->makeCustomer($this->store);
        $this->makeCreditInvoice($this->store, $customer, '100.00');
        $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/customers/{$customer->id}/debts/pay-all", [
            'method' => 'palpay', 'amount' => '40.00', 'receiving_account_id' => $this->palpay->id,
        ], $this->idem())->assertCreated();

        $rows = $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/dashboard?period=today')->assertOk()->json('data.money_in');

        $this->assertSame([
            [
                'method' => 'palpay',
                'account' => ['id' => $this->palpay->id, 'name' => 'حساب المحل', 'identifier' => '0599000000'],
                'sales' => '20.00',
                'repayments' => '40.00',
                'total' => '60.00',
            ],
            ['method' => 'cash', 'account' => null, 'sales' => '10.00', 'repayments' => '0.00', 'total' => '10.00'],
            ['method' => 'jawwal_pay', 'account' => null, 'sales' => '10.00', 'repayments' => '0.00', 'total' => '10.00'],
        ], $rows);

        // Staff phones do not get it.
        $this->assertNull(
            $this->actingAs($this->makeUser($this->store, 'employee'), 'sanctum')->getJson('/api/v1/dashboard?period=today')->json('data.money_in'),
        );
    }

    public function test_cash_never_names_an_account_and_older_apps_still_sell(): void
    {
        $this->sell(['payment_method' => 'cash', 'receiving_account_id' => $this->palpay->id])
            ->assertCreated()->assertJsonPath('data.receiving_account', null);
        // An app that has not received the update yet sends no account.
        $this->sell(['payment_method' => 'palpay'])->assertCreated()->assertJsonPath('data.receiving_account', null);
    }
}
