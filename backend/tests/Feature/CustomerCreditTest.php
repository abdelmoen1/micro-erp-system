<?php

namespace Tests\Feature;

use App\Models\Customer;
use App\Models\Debt;
use App\Models\Payment;
use App\Models\ReceivingAccount;
use App\Models\Store;
use App\Models\User;
use App\Services\CustomerCreditService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * A customer added from the customers tab opens at once, and a customer may pay more than they owe:
 * the extra stays with the shop as the customer's credit and pays their next debt.
 */
class CustomerCreditTest extends TestCase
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

    /** The bug: a new customer with no sale, debt or payment broke the profile (500 on /summary). */
    public function test_a_new_customer_profile_loads(): void
    {
        $id = $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/customers', ['name' => 'أبو خالد', 'phone' => '0599000111'])
            ->assertCreated()
            ->json('customer.id');

        $this->getJson("/api/v1/customers/{$id}/summary")
            ->assertOk()
            ->assertJsonPath('data.remaining', '0.00')
            ->assertJsonPath('data.last_activity_at', null);
        $this->getJson("/api/v1/debts?customer_id={$id}&bucket=open&sort=due&per_page=50")->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/payments?customer_id={$id}&per_page=10")->assertOk()->assertJsonCount(0, 'data');
        $this->getJson("/api/v1/customers/{$id}/statement")->assertOk()->assertJsonPath('data.closing_balance', '0.00');
    }

    /** Owes 70, pays 100: the debt is settled and 30 stays as credit, counted as money in. */
    public function test_paying_more_than_owed_keeps_the_extra_as_credit(): void
    {
        $customer = $this->makeCustomer($this->store);
        $invoice = $this->makeCreditInvoice($this->store, $customer, '70.00');

        $this->pay($customer, '100.00')
            ->assertCreated()
            ->assertJsonPath('data.total_paid', '100.00')
            ->assertJsonPath('data.remaining_after', '0.00')
            ->assertJsonPath('data.credit_added', '30.00')
            ->assertJsonPath('data.credit_after', '30.00');

        $this->assertSame('0.00', $invoice->debt->fresh()->remaining_amount);
        $extra = Payment::query()->whereNull('debt_id')->sole();
        $this->assertSame([$customer->id, $this->store->id, '30.00'], [$extra->customer_id, $extra->store_id, $extra->amount]);

        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '0.00')
            ->assertJsonPath('data.credit', '30.00')
            ->assertJsonPath('data.paid', '100.00');
        $this->getJson("/api/v1/customers/{$customer->id}/statement")->assertJsonPath('data.closing_balance', '-30.00');
        $this->getJson('/api/v1/customers?status=all')
            ->assertJsonPath('data.0.balance', '0.00')
            ->assertJsonPath('data.0.credit', '30.00');
        // One operation of 100 in the customer's payments and in the day's collections.
        $this->getJson("/api/v1/payments?customer_id={$customer->id}")
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.total_amount', '100.00');
        $this->getJson('/api/v1/dashboard')->assertOk()->assertJsonPath('data.collections.debt_repayments', '100.00');
    }

    /** A customer who owes nothing may leave money; a pay-all with no amount still refuses. */
    public function test_a_customer_with_no_debt_can_leave_credit(): void
    {
        $customer = $this->makeCustomer($this->store);

        $this->actingAs($this->owner, 'sanctum')
            ->postJson("/api/v1/customers/{$customer->id}/debts/pay-all", ['method' => 'cash'], $this->idem())
            ->assertStatus(422)
            ->assertJsonPath('code', 'NOTHING_TO_PAY');

        $this->pay($customer, '50.00')
            ->assertCreated()
            ->assertJsonPath('data.debts_count', 0)
            ->assertJsonPath('data.credit_after', '50.00');
    }

    /** The next credit sale is paid from the credit first; no new money is counted for it. */
    public function test_credit_pays_the_next_credit_sale_and_comes_back_on_void(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->pay($customer, '30.00');
        $product = $this->makeProduct($this->store, ['selling_price' => '50.00']);

        $sale = $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/sales', [
            'customer_id' => $customer->id,
            'items' => [['product_id' => $product->id, 'quantity' => 1]],
            'paid_amount' => '0.00',
        ], $this->idem())->assertCreated();
        $invoiceId = $sale->json('data.invoice.id') ?? $sale->json('data.id');
        $debt = Debt::query()->where('invoice_id', $invoiceId)->sole();

        $this->assertSame('20.00', $debt->remaining_amount);
        $this->assertSame('partially_paid', $debt->status);
        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '20.00')
            ->assertJsonPath('data.credit', '0.00');
        $this->getJson("/api/v1/customers/{$customer->id}/statement")->assertJsonPath('data.closing_balance', '20.00');
        // Only the 30 that came in is money: the credit moving onto the sale is not.
        $this->getJson('/api/v1/dashboard')->assertJsonPath('data.collections.debt_repayments', '30.00');
        $this->getJson("/api/v1/payments?customer_id={$customer->id}")->assertJsonCount(1, 'data');

        // The credit payment is not undone by hand; voiding the sale gives the credit back.
        $creditPayment = Payment::query()->where('method', Payment::METHOD_CREDIT)->sole();
        $this->postJson("/api/v1/payments/{$creditPayment->id}/reverse", ['reason' => 'x'], $this->idem())
            ->assertStatus(422)
            ->assertJsonPath('code', 'CREDIT_PAYMENT_NOT_REVERSIBLE');

        $this->postJson("/api/v1/sales/{$invoiceId}/void", ['reason' => 'خطأ'], $this->idem())->assertOk();
        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '0.00')
            ->assertJsonPath('data.credit', '30.00');
    }

    /** An old debt recorded later is paid from the credit too, and deleting it gives the credit back. */
    public function test_credit_pays_a_legacy_debt(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->pay($customer, '25.00');

        $debtId = $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/debts', ['customer_id' => $customer->id, 'amount' => '40.00'], $this->idem())
            ->assertCreated()
            ->json('data.debt.id');

        $this->assertSame('15.00', Debt::findOrFail($debtId)->remaining_amount);

        $this->deleteJson("/api/v1/debts/{$debtId}")->assertOk();
        $this->getJson("/api/v1/customers/{$customer->id}/summary")->assertJsonPath('data.credit', '25.00');
    }

    /** Reversing the overpayment takes the credit back, but not once a later sale used it. */
    public function test_reversing_an_overpayment_needs_its_credit_unused(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->makeCreditInvoice($this->store, $customer, '10.00');
        $group = $this->pay($customer, '40.00')->json('data.payment_group_id');
        $this->makeCreditInvoice($this->store, $customer, '50.00');
        app(CustomerCreditService::class)->apply($this->owner, $this->store->id, $customer->id);

        $this->postJson("/api/v1/payment-groups/{$group}/reverse", ['reason' => 'x'], $this->idem())
            ->assertStatus(422)
            ->assertJsonPath('code', 'CREDIT_ALREADY_USED');

        $other = $this->makeCustomer($this->store);
        $this->makeCreditInvoice($this->store, $other, '10.00');
        $otherGroup = $this->pay($other, '40.00')->json('data.payment_group_id');
        $this->postJson("/api/v1/payment-groups/{$otherGroup}/reverse", ['reason' => 'x'], $this->idem())->assertOk();
        $this->getJson("/api/v1/customers/{$other->id}/summary")
            ->assertJsonPath('data.remaining', '10.00')
            ->assertJsonPath('data.credit', '0.00');
    }

    /** Credit paid by transfer lands in the account it arrived on. */
    public function test_credit_by_transfer_counts_in_its_account(): void
    {
        $account = ReceivingAccount::create([
            'store_id' => $this->store->id, 'provider' => 'palpay', 'account_name' => 'حساب المحل', 'account_identifier' => '0599000001',
        ]);
        $customer = $this->makeCustomer($this->store);
        $this->makeCreditInvoice($this->store, $customer, '20.00');

        $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/customers/{$customer->id}/debts/pay-all", [
            'amount' => '60.00', 'method' => 'palpay', 'receiving_account_id' => $account->id,
        ], $this->idem())->assertCreated();

        $row = collect($this->getJson('/api/v1/receiving-accounts/summary')->json('data'))->firstWhere('account_name', 'حساب المحل');
        $this->assertSame('60.00', $row['total_in']);
    }

    /** A customer holding credit is history: they cannot be deleted. */
    public function test_a_customer_with_credit_cannot_be_deleted(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->pay($customer, '5.00');

        $this->deleteJson("/api/v1/customers/{$customer->id}")->assertStatus(422);
    }

    /**
     * Offline, the phone says how much extra it meant to leave. That much becomes credit; more
     * than that means the balance moved meanwhile, and the payment is held for review (D-03).
     */
    public function test_an_offline_payment_keeps_only_the_extra_the_cashier_meant(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->makeCreditInvoice($this->store, $customer, '20.00');

        $applied = $this->syncPayment($customer, ['amount' => '50.00', 'credit' => '30.00'])->json('results.0');
        $this->assertSame('applied', $applied['status']);
        $this->getJson("/api/v1/customers/{$customer->id}/summary")->assertJsonPath('data.credit', '30.00');

        // Another phone, offline, thought 20 was still owed and meant no extra: held, not applied.
        $held = $this->syncPayment($customer, ['amount' => '20.00'])->json('results.0');
        $this->assertSame('conflict', $held['status']);
        $this->getJson("/api/v1/customers/{$customer->id}/summary")->assertJsonPath('data.credit', '30.00');
    }

    private function syncPayment(Customer $customer, array $payload)
    {
        return $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/sync/batch', ['device_id' => 'phone-1', 'items' => [[
            'client_transaction_id' => (string) Str::uuid(),
            'seq' => 1,
            'type' => 'payment',
            'occurred_at' => now()->subMinutes(5)->toIso8601String(),
            'payload' => ['customer_id' => $customer->id, 'method' => 'cash'] + $payload,
        ]]]);
    }

    /**
     * Credit 30 paid 30 of a 50 credit sale. Goods worth 40 come back: 20 comes off the debt and
     * 20 goes back to the credit, none out of the till. Cancelling the return puts it all back.
     */
    public function test_a_return_on_a_sale_the_credit_paid_goes_back_to_the_credit(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->pay($customer, '30.00');
        $sale = $this->creditSale($customer, '0.00');
        $this->assertSame('20.00', Debt::query()->where('invoice_id', $sale['id'])->sole()->remaining_amount);

        $return = $this->returnGoods($sale, 4)
            ->assertCreated()
            ->assertJsonPath('data.total_amount', '40.00')
            ->assertJsonPath('data.debt_reduction', '20.00')
            ->assertJsonPath('data.credit_restored', '20.00')
            ->assertJsonPath('data.refund_amount', '0.00');

        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '0.00')
            ->assertJsonPath('data.credit', '20.00');
        $this->getJson("/api/v1/customers/{$customer->id}/statement")->assertJsonPath('data.closing_balance', '-20.00');
        // Nothing left the till for it.
        $this->getJson('/api/v1/dashboard')
            ->assertJsonPath('data.returns.refunded', '0.00')
            ->assertJsonPath('data.returns.credit_restored', '20.00');

        $this->postJson("/api/v1/returns/sales/{$return->json('data.id')}/void", ['reason' => 'خطأ'], $this->idem())->assertOk();
        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '20.00')
            ->assertJsonPath('data.credit', '0.00');
        $this->getJson("/api/v1/customers/{$customer->id}/statement")->assertJsonPath('data.closing_balance', '20.00');
    }

    /** Paid 10 at the till, 30 by credit, 10 owed: a full return is 10 off the debt, 30 to credit, 10 cash. */
    public function test_a_full_return_splits_debt_credit_and_cash(): void
    {
        $customer = $this->makeCustomer($this->store);
        $this->pay($customer, '30.00');
        $sale = $this->creditSale($customer, '10.00');

        $this->returnGoods($sale, 5)
            ->assertCreated()
            ->assertJsonPath('data.debt_reduction', '10.00')
            ->assertJsonPath('data.credit_restored', '30.00')
            ->assertJsonPath('data.refund_amount', '10.00');

        $this->getJson("/api/v1/customers/{$customer->id}/summary")
            ->assertJsonPath('data.remaining', '0.00')
            ->assertJsonPath('data.credit', '30.00');
        $this->assertSame('0.00', Debt::query()->where('invoice_id', $sale['id'])->sole()->remaining_amount);
    }

    /** No credit on the sale: the return is exactly as before (debt first, then cash). */
    public function test_a_return_with_no_credit_is_unchanged(): void
    {
        $customer = $this->makeCustomer($this->store);
        $sale = $this->creditSale($customer, '30.00');

        $this->returnGoods($sale, 4)
            ->assertJsonPath('data.debt_reduction', '20.00')
            ->assertJsonPath('data.credit_restored', '0.00')
            ->assertJsonPath('data.refund_amount', '20.00');
    }

    /** @return array<string, mixed> a sale of 5 × 10.00 to the customer, [paid] at the till */
    private function creditSale(Customer $customer, string $paid): array
    {
        $product = $this->makeProduct($this->store, ['selling_price' => '10.00']);

        return $this->actingAs($this->owner, 'sanctum')->postJson('/api/v1/sales', [
            'customer_id' => $customer->id,
            'items' => [['product_id' => $product->id, 'quantity' => 5]],
            'paid_amount' => $paid,
        ] + ($paid !== '0.00' ? ['payment_method' => 'cash'] : []), $this->idem())->assertCreated()->json('data');
    }

    private function returnGoods(array $sale, int $quantity)
    {
        return $this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/sales/{$sale['id']}/returns", [
            'items' => [['invoice_item_id' => $sale['items'][0]['id'], 'quantity' => $quantity]],
            'reason' => 'رجّعها',
        ], $this->idem());
    }

    private function pay(Customer $customer, string $amount)
    {
        return $this->actingAs($this->owner, 'sanctum')
            ->postJson("/api/v1/customers/{$customer->id}/debts/pay-all", ['amount' => $amount, 'method' => 'cash'], $this->idem());
    }
}
