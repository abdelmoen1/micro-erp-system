<?php

namespace Tests\Feature;

use App\Models\Payment;
use App\Models\PurchaseInvoice;
use App\Models\Store;
use App\Models\Supplier;
use App\Models\SupplierPayment;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/** GET /alerts: what the phone's notifications say. */
class AlertsTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private Store $store;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        // 10:00 in Gaza on 15 Nov.
        $this->travelTo(CarbonImmutable::parse('2026-11-15 08:00:00', 'UTC'));
        $this->store = $this->makeStore();
        $this->owner = $this->makeUser($this->store);
    }

    private function deliver(Supplier $supplier, string $total, string $localDate): PurchaseInvoice
    {
        $invoice = PurchaseInvoice::create(['store_id' => $this->store->id, 'supplier_id' => $supplier->id, 'total' => $total, 'created_by' => $this->owner->id]);
        $invoice->forceFill(['created_at' => CarbonImmutable::parse($localDate . ' 12:00', 'Asia/Gaza')->utc()])->save();

        return $invoice;
    }

    private function pay(Supplier $supplier, string $amount): void
    {
        SupplierPayment::create(['store_id' => $this->store->id, 'supplier_id' => $supplier->id, 'amount' => $amount, 'method' => 'cash', 'created_by' => $this->owner->id]);
    }

    public function test_the_owner_sees_debts_moved_yesterday_and_what_is_due_or_overdue(): void
    {
        $customer = $this->makeCustomer($this->store);
        $late = $this->makeCreditInvoice($this->store, $customer, '100.00');
        $late->debt->forceFill(['due_date' => '2026-11-10'])->save();
        $due = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store), '40.00');
        $due->debt->forceFill(['due_date' => '2026-11-15'])->save();
        // Yesterday (Gaza): a new 60.00 debt and 25.00 repaid on the overdue one.
        $yesterday = CarbonImmutable::parse('2026-11-14 15:00', 'Asia/Gaza')->utc();
        $new = $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store), '60.00');
        $new->debt->forceFill(['created_at' => $yesterday])->save();
        foreach ([$late, $due] as $old) {
            $old->debt->forceFill(['created_at' => $yesterday->subDays(3)])->save();
        }
        Payment::create(['store_id' => $this->store->id, 'debt_id' => $late->debt->id, 'customer_id' => $customer->id, 'amount' => '25.00', 'method' => 'cash', 'paid_at' => $yesterday]);
        $late->debt->forceFill(['remaining_amount' => '75.00', 'status' => 'partially_paid'])->save();

        $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/alerts')
            ->assertOk()
            ->assertJsonPath('data.date', '2026-11-15')
            ->assertJsonPath('data.debts.total_remaining', '175.00')
            ->assertJsonPath('data.debts.customers', 3)
            ->assertJsonPath('data.debts.yesterday.added', '60.00')
            ->assertJsonPath('data.debts.yesterday.collected', '25.00')
            ->assertJsonPath('data.debts.yesterday.net', '35.00')
            ->assertJsonPath('data.debts.due_today.count', 1)
            ->assertJsonPath('data.debts.due_today.amount', '40.00')
            ->assertJsonPath('data.debts.overdue.count', 1)
            ->assertJsonPath('data.debts.overdue.amount', '75.00')
            ->assertJsonPath('data.debts.overdue.customers', 1)
            ->assertJsonPath('data.subscription.lifecycle', $this->store->lifecycle());
    }

    public function test_a_supplier_is_late_from_the_oldest_delivery_its_payments_have_not_covered(): void
    {
        // Paid 100 of 150: the old delivery is covered, the one of 3 days ago is not → not late.
        $recent = Supplier::create(['store_id' => $this->store->id, 'name' => 'Recent']);
        $this->deliver($recent, '100.00', '2026-10-20');
        $this->deliver($recent, '50.00', '2026-11-12');
        $this->pay($recent, '100.00');

        // Paid 30 of 200 over two deliveries: part of the one of 10 days ago is still owed → late.
        $late = Supplier::create(['store_id' => $this->store->id, 'name' => 'Late']);
        $this->deliver($late, '120.00', '2026-11-05');
        $this->deliver($late, '80.00', '2026-11-13');
        $this->pay($late, '30.00');

        // Fully paid: never listed.
        $paid = Supplier::create(['store_id' => $this->store->id, 'name' => 'Paid']);
        $this->deliver($paid, '70.00', '2026-09-01');
        $this->pay($paid, '70.00');

        $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/alerts')
            ->assertOk()
            ->assertJsonPath('data.suppliers.owed_total', '220.00')
            ->assertJsonPath('data.suppliers.owing_count', 2)
            ->assertJsonPath('data.suppliers.late_after_days', 7)
            ->assertJsonPath('data.suppliers.late_count', 1)
            ->assertJsonPath('data.suppliers.late_amount', '170.00')
            ->assertJsonPath('data.suppliers.late.0.name', 'Late')
            ->assertJsonPath('data.suppliers.late.0.unpaid_since', '2026-11-05')
            ->assertJsonPath('data.suppliers.late.0.days', 10);
    }

    public function test_low_and_empty_products_are_listed_with_their_ids(): void
    {
        $low = $this->makeProduct($this->store, ['name' => 'Low', 'current_stock' => 2]);
        $empty = $this->makeProduct($this->store, ['name' => 'Empty', 'current_stock' => 0]);
        $this->makeProduct($this->store, ['name' => 'Plenty', 'current_stock' => 50]);
        $this->makeProduct($this->makeStore('Theirs'), ['name' => 'Theirs', 'current_stock' => 0]);

        $this->actingAs($this->owner, 'sanctum')->getJson('/api/v1/alerts')
            ->assertOk()
            ->assertJsonPath('data.stock.low_count', 2)
            ->assertJsonPath('data.stock.out_count', 1)
            ->assertJsonPath('data.stock.low_ids', [$low->id, $empty->id])
            ->assertJsonPath('data.stock.items.0.name', 'Empty');
    }

    public function test_an_employee_gets_the_stock_and_no_money(): void
    {
        $this->makeProduct($this->store, ['current_stock' => 1]);
        $this->makeCreditInvoice($this->store, $this->makeCustomer($this->store));

        $this->actingAs($this->makeUser($this->store, 'employee'), 'sanctum')->getJson('/api/v1/alerts')
            ->assertOk()
            ->assertJsonPath('data.stock.low_count', 1)
            ->assertJsonPath('data.debts', null)
            ->assertJsonPath('data.sales', null)
            ->assertJsonPath('data.suppliers', null)
            ->assertJsonPath('data.subscription', null);
    }

    public function test_a_manager_sees_the_money(): void
    {
        $this->actingAs($this->makeUser($this->store, 'manager'), 'sanctum')->getJson('/api/v1/alerts')
            ->assertOk()
            ->assertJsonPath('data.debts.total_remaining', '0.00')
            ->assertJsonPath('data.sales.yesterday.count', 0)
            ->assertJsonPath('data.suppliers.late', []);
    }

    public function test_it_needs_a_signed_in_user(): void
    {
        $this->getJson('/api/v1/alerts')->assertUnauthorized();
    }
}
