<?php

namespace Tests\Feature;

use App\Models\AuditLog;
use App\Models\Customer;
use App\Models\Debt;
use App\Models\Invoice;
use App\Models\Store;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * The customer's debt statement link: the shop sends it on WhatsApp (pressing Send itself) and the
 * customer opens /s/{token} without signing in. The token is long, random and stored only as a hash
 * (plus an encrypted copy for re-sending); owners and managers can renew or stop it.
 */
class StatementLinkTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;
    private User $owner;
    private Customer $customer;

    protected function setUp(): void
    {
        parent::setUp();
        config(['hisbah.web_url' => 'https://web.test']);
        $this->store = $this->makeStore('بقالة الأمل');
        $this->owner = $this->makeUser($this->store);
        $this->customer = $this->makeCustomer($this->store, '0599123456');
    }

    private function createLink(?User $as = null, array $body = [])
    {
        return $this->actingAs($as ?? $this->owner, 'sanctum')
            ->postJson("/api/v1/customers/{$this->customer->id}/statement-link", $body);
    }

    private function tokenOf(string $url): string
    {
        return substr($url, strlen('https://web.test/s/'));
    }

    /** The customer's side: no session at all. */
    private function openStatement(string $token)
    {
        $this->app['auth']->forgetGuards();

        return $this->withHeaders(['Authorization' => ''])->getJson("/api/v1/public/statements/{$token}");
    }

    public function test_owner_gets_one_unguessable_link_that_does_not_carry_the_customer(): void
    {
        $this->makeCreditInvoice($this->store, $this->customer, '120.00');

        $first = $this->createLink()->assertOk()
            ->assertJsonPath('data.active', true)
            ->assertJsonPath('data.total_due', '120.00')
            ->assertJsonPath('data.whatsapp_phone', '970599123456');

        $url = $first->json('data.url');
        $token = $this->tokenOf($url);
        $this->assertStringStartsWith('https://web.test/s/', $url);
        $this->assertMatchesRegularExpression('/^[A-Za-z0-9]{43}$/', $token);
        $this->assertStringNotContainsString('599123456', $url);
        // Random, not derived from the customer: the next customer's token shares no prefix with it.
        $next = $this->makeCustomer($this->store);
        $other = $this->tokenOf($this->actingAs($this->owner, 'sanctum')->postJson("/api/v1/customers/{$next->id}/statement-link")->json('data.url'));
        $this->assertNotSame(substr($token, 0, 8), substr($other, 0, 8));

        // Sending again sends the same link.
        $this->createLink()->assertOk()->assertJsonPath('data.url', $url);
        $this->getJson("/api/v1/customers/{$this->customer->id}/statement-link")->assertOk()->assertJsonPath('data.url', $url);

        // The database finds it by hash; the token itself is never stored in clear.
        $row = DB::table('customers')->where('id', $this->customer->id)->first();
        $this->assertSame(hash('sha256', $token), $row->statement_token_hash);
        $this->assertNotSame($token, $row->statement_token);
        $this->assertStringNotContainsString($token, $row->statement_token);
        // Nor does it leave through the customer endpoints.
        $this->getJson("/api/v1/customers/{$this->customer->id}")->assertOk()->assertJsonMissingPath('data.statement_token');
        // Created once for this customer, however often it is sent.
        $this->assertSame(1, AuditLog::where('action', 'customer.statement_link.created')->where('entity_id', (string) $this->customer->id)->count());
    }

    public function test_whatsapp_number_follows_the_palestinian_networks(): void
    {
        foreach (['0599123456' => '970599123456', '0567123456' => '970567123456', '0527123456' => '972527123456', '٠٥٩٩١٢٣٤٥٦' => '970599123456', '12345' => null] as $saved => $wa) {
            $this->customer->forceFill(['phone' => $saved])->save();
            $this->createLink()->assertOk()->assertJsonPath('data.whatsapp_phone', $wa);
        }
    }

    public function test_public_page_shows_the_total_and_each_open_invoice_in_full(): void
    {
        $older = $this->makeCreditInvoice($this->store, $this->customer, '90.00');
        $older->forceFill(['discount_amount' => '10.00', 'paid_amount' => '0.00'])->save();
        $this->actingAs($this->owner, 'sanctum')
            ->postJson("/api/v1/customers/{$this->customer->id}/debts/pay-all", ['amount' => '30.00', 'method' => 'cash'], $this->idem())
            ->assertCreated();

        // A fully paid invoice and a voided one are not on the statement.
        $paid = $this->makeCreditInvoice($this->store, $this->customer, '50.00');
        $paid->debt->forceFill(['remaining_amount' => '0.00', 'status' => 'paid'])->save();
        $voided = $this->makeCreditInvoice($this->store, $this->customer, '70.00');
        $voided->forceFill(['status' => Invoice::STATUS_VOIDED])->save();
        $voided->debt->forceFill(['remaining_amount' => '0.00', 'status' => Debt::STATUS_CANCELLED])->save();

        $newer = $this->makeCreditInvoice($this->store, $this->customer, '25.50');
        // Another customer's debt never shows.
        $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store), '999.00');

        $token = $this->tokenOf($this->createLink()->json('data.url'));
        $page = $this->openStatement($token)->assertOk()
            ->assertHeader('X-Robots-Tag', 'noindex, nofollow')
            ->assertJsonPath('data.store.name', 'بقالة الأمل')
            ->assertJsonPath('data.customer.name', $this->customer->name)
            ->assertJsonPath('data.total_due', '85.50')
            ->assertJsonCount(2, 'data.invoices')
            ->assertJsonPath('data.invoices.0.number', $newer->id)
            ->assertJsonPath('data.invoices.0.remaining_amount', '25.50')
            ->assertJsonPath('data.invoices.1.number', $older->id)
            ->assertJsonPath('data.invoices.1.kind', 'sale')
            ->assertJsonPath('data.invoices.1.subtotal_amount', '100.00')
            ->assertJsonPath('data.invoices.1.discount_amount', '10.00')
            ->assertJsonPath('data.invoices.1.total_amount', '90.00')
            ->assertJsonPath('data.invoices.1.paid_amount', '30.00')
            ->assertJsonPath('data.invoices.1.paid_later', '30.00')
            ->assertJsonPath('data.invoices.1.remaining_amount', '60.00')
            ->assertJsonPath('data.invoices.1.items.0.name', 'Item')
            ->assertJsonPath('data.invoices.1.items.0.quantity', '1')
            ->assertJsonPath('data.invoices.1.items.0.unit_price', '90.00');

        $this->assertStringContainsString('no-store', $page->headers->get('Cache-Control'));
        // Read-only and minimal: no phone numbers, ids or notes of the shop.
        $body = $page->getContent();
        $this->assertStringNotContainsString('0599123456', $body);
        $this->assertStringNotContainsString('customer_id', $body);
        $this->assertStringNotContainsString('product_id', $body);
    }

    public function test_an_old_debt_shows_without_lines(): void
    {
        $this->actingAs($this->owner, 'sanctum')
            ->postJson('/api/v1/debts', ['customer_id' => $this->customer->id, 'amount' => '40.00', 'originated_on' => now()->subYear()->toDateString(), 'note' => 'دفتر قديم'], $this->idem())
            ->assertCreated();

        $page = $this->openStatement($this->tokenOf($this->createLink()->json('data.url')))->assertOk()
            ->assertJsonPath('data.total_due', '40.00')
            ->assertJsonPath('data.invoices.0.kind', 'opening_debt')
            ->assertJsonPath('data.invoices.0.items', []);
        // The shop's own note stays with the shop.
        $this->assertStringNotContainsString('دفتر قديم', $page->getContent());
    }

    public function test_renewing_stops_the_old_link_and_only_owner_or_manager_may(): void
    {
        $employee = $this->makeUser($this->store, 'employee');
        $old = $this->tokenOf($this->createLink($employee)->assertOk()->json('data.url'));

        $this->createLink($employee, ['renew' => true])->assertForbidden();
        $this->openStatement($old)->assertOk();

        $new = $this->tokenOf($this->createLink($this->makeUser($this->store, 'manager'), ['renew' => true])->assertOk()->json('data.url'));
        $this->assertNotSame($old, $new);
        $this->openStatement($old)->assertNotFound()->assertJsonPath('code', 'STATEMENT_LINK_INVALID');
        $this->openStatement($new)->assertOk();
        $this->assertSame(1, AuditLog::where('action', 'customer.statement_link.renewed')->count());
    }

    public function test_stopping_the_link_closes_the_page(): void
    {
        $token = $this->tokenOf($this->createLink()->json('data.url'));

        $this->actingAs($this->makeUser($this->store, 'employee'), 'sanctum')
            ->deleteJson("/api/v1/customers/{$this->customer->id}/statement-link")->assertForbidden();

        $this->actingAs($this->owner, 'sanctum')
            ->deleteJson("/api/v1/customers/{$this->customer->id}/statement-link")
            ->assertOk()->assertJsonPath('data.active', false)->assertJsonPath('data.url', null);

        $this->openStatement($token)->assertNotFound();
        $this->assertNull($this->customer->fresh()->statement_token_hash);
        $this->assertSame(1, AuditLog::where('action', 'customer.statement_link.revoked')->count());

        // Sending again afterwards makes a new link.
        $again = $this->tokenOf($this->createLink()->json('data.url'));
        $this->assertNotSame($token, $again);
    }

    public function test_wrong_tokens_and_other_stores_get_nothing(): void
    {
        $this->openStatement(str_repeat('a', 43))->assertNotFound()->assertJsonPath('code', 'STATEMENT_LINK_INVALID');
        $this->openStatement('short')->assertNotFound();
        $this->getJson('/api/v1/public/statements/' . str_repeat('a', 42) . '-')->assertNotFound();

        $otherOwner = $this->makeUser($this->makeStore('Other'));
        $this->createLink($otherOwner)->assertNotFound();
        $this->actingAs($otherOwner, 'sanctum')->getJson("/api/v1/customers/{$this->customer->id}/statement-link")->assertNotFound();
        $this->actingAs($otherOwner, 'sanctum')->deleteJson("/api/v1/customers/{$this->customer->id}/statement-link")->assertNotFound();
    }

    public function test_deleted_customer_or_suspended_shop_closes_the_page(): void
    {
        $token = $this->tokenOf($this->createLink()->json('data.url'));

        $this->store->forceFill(['status' => Store::STATUS_SUSPENDED])->save();
        $this->openStatement($token)->assertNotFound();

        $this->store->forceFill(['status' => Store::STATUS_ACTIVE])->save();
        $this->openStatement($token)->assertOk();

        $this->customer->delete();
        $this->openStatement($token)->assertNotFound();
    }

    public function test_guest_mode_cannot_make_links(): void
    {
        $this->store->forceFill(['is_demo' => true])->save();

        $this->createLink()->assertForbidden()->assertJsonPath('code', 'GUEST_MODE');
    }
}
