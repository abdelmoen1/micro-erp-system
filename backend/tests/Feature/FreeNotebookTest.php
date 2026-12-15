<?php

namespace Tests\Feature;

use App\Models\Store;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Str;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * The owner's 2026-12-14 decisions: a 30-day trial, and after it the debt notebook stays free
 * (customers, their debts and repayments, the statement link) while the till, stock, suppliers,
 * staff and reports wait for a subscription. HISBAH_FREE_NOTEBOOK=false brings back the old lock.
 */
class FreeNotebookTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        config(['hisbah.trial_days' => 30, 'hisbah.free_notebook' => true]);
    }

    private function expiredStore(): Store
    {
        $store = $this->makeStore('Shop');
        $store->forceFill(['trial_ends_at' => now()->subMinute()])->save();

        return $store->fresh();
    }

    public function test_a_new_store_gets_thirty_days_by_default(): void
    {
        Carbon::setTestNow('2026-12-15 10:00:00');

        $store = Store::create(['name' => 'Direct']);

        $this->assertSame('2027-01-14 10:00:00', $store->fresh()->trial_ends_at->format('Y-m-d H:i:s'));
        $this->assertSame(30, Store::trialDays());
    }

    public function test_after_the_trial_the_debt_notebook_stays_open(): void
    {
        $store = $this->expiredStore();
        $owner = $this->makeUser($store, 'owner');
        $customer = $this->makeCustomer($store, '0599111222');
        $this->makeCreditInvoice($store, $customer, '40.00');
        $api = $this->actingAs($owner, 'sanctum');

        $api->getJson('/api/v1/me')->assertOk()
            ->assertJsonPath('user.store.has_access', false)
            ->assertJsonPath('user.store.free_notebook', true);
        $api->getJson('/api/v1/subscription')->assertOk()->assertJsonPath('data.free_notebook', true);

        $api->getJson('/api/v1/customers')->assertOk();
        $api->postJson('/api/v1/customers', ['name' => 'أبو محمد', 'phone' => '0599333444'])->assertCreated();
        $newId = \App\Models\Customer::where('store_id', $store->id)->where('name', 'أبو محمد')->value('id');
        $api->getJson("/api/v1/customers/{$customer->id}/summary")->assertOk();
        $api->getJson("/api/v1/customers/{$customer->id}/debts")->assertOk();
        $api->getJson('/api/v1/receiving-accounts')->assertOk();

        // An old debt written by hand (the free shop has no till), then its repayment.
        $api->postJson('/api/v1/debts', ['customer_id' => $newId, 'amount' => '25.00'], $this->idem())->assertCreated();
        $api->postJson("/api/v1/customers/{$customer->id}/debts/pay-all", ['method' => 'cash'], $this->idem())->assertCreated();
        $this->assertDatabaseHas('debts', ['customer_id' => $customer->id, 'remaining_amount' => 0, 'status' => 'paid']);

        // The statement link: created once, the same link when sent again, with the SMS number.
        $first = $api->postJson("/api/v1/customers/{$customer->id}/statement-link")->assertOk()
            ->assertJsonPath('data.active', true)
            ->assertJsonPath('data.sms_phone', '0599111222')
            ->json('data.url');
        $again = $api->postJson("/api/v1/customers/{$customer->id}/statement-link")->assertOk()->json('data.url');
        $this->assertSame($first, $again, 'A lost link is sent again, not replaced.');
        $this->getJson('/api/v1/public/statements/' . Str::afterLast($first, '/s/'))->assertOk();
    }

    public function test_after_the_trial_the_rest_of_the_shop_stays_locked(): void
    {
        $store = $this->expiredStore();
        $owner = $this->makeUser($store, 'owner');

        foreach ([['GET', '/dashboard'], ['GET', '/products'], ['GET', '/sales'], ['POST', '/sales'], ['GET', '/suppliers'],
            ['POST', '/purchases'], ['GET', '/users'], ['POST', '/invitations'], ['GET', '/my-store'], ['POST', '/stock-adjustments'],
            ['GET', '/receiving-accounts/summary'], ['GET', '/sync/conflicts']] as [$method, $uri]) {
            $this->actingAs($owner, 'sanctum')->json($method, '/api/v1' . $uri, ['name' => 'x'], $this->idem())
                ->assertForbidden()
                ->assertJsonPath('code', 'SUBSCRIPTION_EXPIRED')
                ->assertJsonPath('details.free_notebook', true);
        }
    }

    public function test_offline_repayments_sync_but_a_queued_sale_waits_for_the_subscription(): void
    {
        $store = $this->expiredStore();
        $owner = $this->makeUser($store, 'owner');
        $customer = $this->makeCustomer($store);
        $this->makeCreditInvoice($store, $customer, '30.00');
        $product = $this->makeProduct($store, ['selling_price' => '5.00']);

        $payment = fn() => [
            'client_transaction_id' => (string) Str::uuid(), 'seq' => 1, 'type' => 'payment',
            'occurred_at' => now()->subMinutes(5)->toIso8601String(),
            'payload' => ['customer_id' => $customer->id, 'method' => 'cash', 'amount' => '10.00'],
        ];
        $sale = [
            'client_transaction_id' => (string) Str::uuid(), 'seq' => 2, 'type' => 'sale',
            'occurred_at' => now()->subMinutes(4)->toIso8601String(),
            'payload' => ['payment_type' => 'cash', 'items' => [['product_id' => $product->id, 'quantity' => 1]]],
        ];

        $this->actingAs($owner, 'sanctum')->postJson('/api/v1/sync/batch', ['device_id' => 'phone-1', 'items' => [$payment(), $sale]])
            ->assertForbidden()->assertJsonPath('code', 'SUBSCRIPTION_EXPIRED');
        $this->assertDatabaseCount('payments', 0);

        $this->actingAs($owner, 'sanctum')->postJson('/api/v1/sync/batch', ['device_id' => 'phone-1', 'items' => [$payment()]])
            ->assertOk();
        $this->assertDatabaseHas('debts', ['customer_id' => $customer->id, 'remaining_amount' => 20]);
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/sync/bootstrap?entity=customers')->assertOk();
    }

    public function test_switching_the_free_notebook_off_locks_it_again(): void
    {
        config(['hisbah.free_notebook' => false]);
        $store = $this->expiredStore();
        $owner = $this->makeUser($store, 'owner');

        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/customers')
            ->assertForbidden()
            ->assertJsonPath('code', 'SUBSCRIPTION_EXPIRED')
            ->assertJsonPath('details.free_notebook', false);
    }

    public function test_a_store_in_its_trial_still_has_everything(): void
    {
        $owner = $this->makeUser($this->makeStore('Shop'), 'owner');

        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/dashboard')->assertOk();
        $this->actingAs($owner, 'sanctum')->getJson('/api/v1/subscription')
            ->assertJsonPath('data.state', 'trial')
            ->assertJsonPath('data.trial_days_left', 30);
    }
}
