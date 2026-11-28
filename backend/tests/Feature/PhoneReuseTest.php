<?php

namespace Tests\Feature;

use App\Models\AccountDeletionRequest;
use App\Models\Invoice;
use App\Models\Store;
use App\Models\User;
use App\Services\SaleService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * 2026-11-29: a number whose account was deleted could not start a new store («هذا الرقم مسجّل
 * لحساب آخر»). A deleted store keeps its accounts through the grace period (and the hourly job
 * that ends it does not run on the server), and a stopped staff account kept its number. Both
 * numbers are now free to take; an active account's number never is.
 */
class PhoneReuseTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private function register(string $phone, string $store = 'New shop')
    {
        return $this->postJson('/api/v1/register', [
            'store_name' => $store,
            'owner_name' => 'Owner',
            'owner_phone' => $phone,
            'password' => 'password',
            'password_confirmation' => 'password',
        ]);
    }

    public function test_an_owner_who_deleted_their_store_can_start_a_new_one_with_the_same_number(): void
    {
        $old = $this->makeStore('Old shop');
        $owner = $this->makeUser($old, 'owner', ['phone' => '0599111222']);
        $staff = $this->makeUser($old, 'employee', ['phone' => '0599111333']);
        $this->actingAs($owner, 'sanctum')
            ->postJson('/api/v1/me/deletion', ['password' => 'password', 'confirm_store_name' => 'Old shop'])
            ->assertCreated();
        $this->app['auth']->forgetGuards();
        $this->assertTrue($old->fresh()->isClosing());

        $this->register('0599111222')->assertCreated()->assertJsonPath('user.phone', '0599111222');

        // The deletion the owner asked for is done now, rather than at the end of the grace period.
        $this->assertNull(Store::find($old->id));
        $this->assertNull(User::find($staff->id));
        $this->assertSame(AccountDeletionRequest::COMPLETED, AccountDeletionRequest::firstOrFail()->status);
        $this->assertSame(1, User::where('phone', '0599111222')->count());
    }

    public function test_a_stopped_staff_member_can_start_a_store_and_the_old_shop_keeps_its_sales(): void
    {
        $shop = $this->makeStore('Shop');
        $owner = $this->makeUser($shop, 'owner');
        $employee = $this->makeUser($shop, 'employee', ['phone' => '0599444555']);
        $sale = app(SaleService::class)->create($employee, [
            'items' => [['product_id' => $this->makeProduct($shop)->id, 'quantity' => 1]],
            'paid_amount' => '10.00',
            'payment_method' => 'cash',
        ])['invoice'];
        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/users/{$employee->id}/deactivate")->assertOk();
        $this->app['auth']->forgetGuards();

        $this->register('0599444555')->assertCreated();

        $gone = $employee->fresh();
        $this->assertNull($gone->phone);
        $this->assertNotNull(Invoice::find($sale->id), 'the shop keeps the sales the employee made');
        $this->assertSame($employee->id, Invoice::find($sale->id)->created_by);
    }

    public function test_a_stopped_staff_members_number_can_go_to_another_account(): void
    {
        $shop = $this->makeStore('Shop');
        $owner = $this->makeUser($shop, 'owner');
        $employee = $this->makeUser($shop, 'employee', ['phone' => '0599777888']);
        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/users/{$employee->id}/deactivate")->assertOk();
        $this->app['auth']->forgetGuards();

        // Another account of another store moves to that number.
        $other = $this->makeUser($this->makeStore('Other'), 'owner', ['phone' => '0599000999']);
        $this->actingAs($other, 'sanctum')->patchJson('/api/v1/me/phone', ['phone' => '0599777888', 'current_password' => 'password'])->assertOk();
        $this->assertSame('0599777888', $other->fresh()->phone);
        $this->assertNull($employee->fresh()->phone);
    }

    public function test_an_active_account_keeps_its_number(): void
    {
        $shop = $this->makeStore('Shop');
        $this->makeUser($shop, 'owner', ['phone' => '0599222333']);
        $this->makeUser($shop, 'employee', ['phone' => '0599222444']);

        $this->register('0599222333')->assertUnprocessable()
            ->assertJsonPath('errors.owner_phone.0', 'هذا الرقم مسجّل لحساب آخر. سجّل الدخول به، أو استعمل «نسيت كلمة المرور».');
        $this->register('0599222444')->assertUnprocessable()->assertJsonValidationErrors(['owner_phone']);
        $this->assertSame(1, Store::count());
    }

    public function test_the_platform_owners_number_is_never_released(): void
    {
        $shop = $this->makeStore('Platform');
        $this->makeUser($shop, 'owner', ['phone' => '0592288354', 'is_platform_admin' => true]);
        $shop->forceFill(['deletion_scheduled_for' => now()->addDay()])->save();

        $this->register('0592288354')->assertUnprocessable()->assertJsonValidationErrors(['owner_phone']);
        $this->assertNotNull(Store::find($shop->id));
    }
}
