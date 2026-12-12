<?php

namespace Tests\Feature;

use App\Models\Store;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\Support\BuildsShopData;
use Tests\TestCase;

/**
 * The platform owner without a shop of their own: `hisbah:platform-admin --leave-store` takes the
 * account out of its shop, the /admin pages keep working, and every shop endpoint stays closed.
 */
class PlatformAdminWithoutStoreTest extends TestCase
{
    use BuildsShopData;
    use RefreshDatabase;

    private function storelessAdmin(): User
    {
        $store = $this->makeStore('إدارة حسبة');
        $admin = $this->makeUser($store, 'owner', ['phone' => '0592288354']);
        $admin->forceFill(['is_platform_admin' => true])->save();
        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(0);

        return $admin->fresh();
    }

    public function test_leave_store_takes_the_admin_out_of_its_shop_and_signs_them_out(): void
    {
        $store = $this->makeStore('إدارة حسبة');
        $admin = $this->makeUser($store, 'owner', ['phone' => '0592288354']);
        $admin->createToken('phone');

        // Granting and leaving in one run.
        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(0);

        $admin->refresh();
        $this->assertTrue($admin->isPlatformAdmin());
        $this->assertNull($admin->store_id);
        $this->assertSame(0, $admin->tokens()->count(), 'Every device signs in again.');
        $this->assertNotNull(Store::find($store->id), 'The shop itself stays until it is deleted from /admin.');

        // Running it again changes nothing.
        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(0);
        $this->assertNull($admin->fresh()->store_id);
    }

    public function test_leave_store_is_refused_while_the_shop_has_other_active_accounts(): void
    {
        $store = $this->makeStore('Shop');
        $admin = $this->makeUser($store, 'owner', ['phone' => '0592288354']);
        $this->makeUser($store, 'employee');

        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(1);

        $this->assertSame($store->id, $admin->fresh()->store_id);
        $this->assertFalse($admin->fresh()->isPlatformAdmin());
    }

    public function test_a_stopped_employee_does_not_keep_the_admin_in_the_shop(): void
    {
        $store = $this->makeStore('إدارة حسبة');
        $admin = $this->makeUser($store, 'owner', ['phone' => '0592288354']);
        $admin->forceFill(['is_platform_admin' => true])->save();
        $stopped = $this->makeUser($store, 'employee', ['status' => User::STATUS_INACTIVE]);

        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(0);

        $this->assertNull($admin->fresh()->store_id);
        $this->assertSame($store->id, $stopped->fresh()->store_id, 'The stopped account stays with the shop.');

        // Deleting the shop from /admin takes the stopped account with it.
        $this->actingAs($admin->fresh(), 'sanctum')
            ->deleteJson("/api/v1/admin/stores/{$store->id}", ['confirm_name' => 'إدارة حسبة'])
            ->assertSuccessful();
        $this->assertNull(User::find($stopped->id));
    }

    public function test_a_storeless_admin_cannot_be_revoked_or_combined_with_revoke(): void
    {
        $admin = $this->storelessAdmin();

        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--revoke' => true])->assertExitCode(1);
        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--revoke' => true, '--leave-store' => true])->assertExitCode(1);

        $this->assertTrue($admin->fresh()->isPlatformAdmin());
    }

    public function test_the_storeless_admin_signs_in_and_works_in_the_admin_pages(): void
    {
        $this->storelessAdmin();
        $shop = $this->makeStore('Customer shop');
        $this->makeUser($shop, 'owner');

        $login = $this->postJson('/api/v1/login', ['login' => '0592288354', 'password' => 'password'])
            ->assertOk()
            ->assertJsonPath('user.store', null)
            ->assertJsonPath('user.store_id', null)
            ->assertJsonPath('user.is_platform_admin', true);
        $headers = ['Authorization' => 'Bearer ' . $login->json('token')];

        $this->getJson('/api/v1/me', $headers)->assertOk()->assertJsonPath('user.store', null);
        $this->getJson('/api/v1/admin/overview', $headers)->assertOk();
        $stores = $this->getJson('/api/v1/admin/stores', $headers)->assertOk();
        $this->assertContains($shop->id, collect($stores->json('data'))->pluck('id')->all());
        $this->getJson("/api/v1/admin/stores/{$shop->id}", $headers)->assertOk();

        $this->postJson('/api/v1/logout', [], $headers)->assertOk();
    }

    public function test_every_shop_endpoint_stays_closed_to_the_storeless_admin(): void
    {
        $admin = $this->storelessAdmin();

        foreach ([
            ['GET', '/api/v1/products'],
            ['GET', '/api/v1/dashboard'],
            ['GET', '/api/v1/customers'],
            ['GET', '/api/v1/subscription'],
            ['PATCH', '/api/v1/me/password'],
            ['POST', '/api/v1/support-tickets'],
        ] as [$method, $uri]) {
            $this->actingAs($admin, 'sanctum')
                ->json($method, $uri)
                ->assertForbidden()
                ->assertJsonPath('code', 'STORE_REQUIRED');
        }
    }

    public function test_the_shop_the_admin_left_can_be_deleted_from_the_admin_pages(): void
    {
        $store = $this->makeStore('إدارة حسبة');
        $admin = $this->makeUser($store, 'owner', ['phone' => '0592288354']);
        $admin->forceFill(['is_platform_admin' => true])->save();

        // While the admin is in it, the shop cannot be deleted.
        $this->actingAs($admin, 'sanctum')
            ->deleteJson("/api/v1/admin/stores/{$store->id}", ['confirm_name' => 'إدارة حسبة'])
            ->assertStatus(409);

        $this->artisan('hisbah:platform-admin', ['phone' => '0592288354', '--leave-store' => true])->assertExitCode(0);
        $admin = $admin->fresh();

        $this->actingAs($admin, 'sanctum')
            ->deleteJson("/api/v1/admin/stores/{$store->id}", ['confirm_name' => 'إدارة حسبة'])
            ->assertSuccessful();

        $this->assertNull(Store::find($store->id));
        $this->assertNotNull(User::find($admin->id), 'The admin account outlives the shop it left.');
        // A platform-wide event: recorded without a store.
        $this->assertDatabaseHas('audit_logs', ['action' => 'platform.store_deleted', 'user_id' => $admin->id, 'store_id' => null]);
    }
}
