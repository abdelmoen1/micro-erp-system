<?php

namespace App\Services\Demo;

use App\Enums\UserRole;
use App\Exceptions\ApiException;
use App\Models\Store;
use App\Models\User;
use App\Services\StoreDeletionService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Guest mode: «جرّب كضيف» opens a sample store that looks a month old (DemoStoreBuilder). It has no
 * phone or password, so it can only be reached with the token handed out here. It lives
 * config('hisbah.demo.hours') through its trial end, is deleted when the guest leaves (logout) or
 * by the hourly prune, and never writes to the shared catalog or shows up in the admin's numbers.
 */
class DemoStoreService
{
    public function __construct(private readonly StoreDeletionService $deletion) {}

    /** A new sample store and its guest owner. */
    public function create(): User
    {
        if (Store::query()->where('is_demo', true)->count() >= max(1, (int) config('hisbah.demo.max_active', 300))) {
            throw new ApiException(503, 'GUEST_BUSY', 'التجربة مزدحمة الآن، حاول بعد قليل أو أنشئ متجرك مباشرة.');
        }

        return DB::transaction(function () {
            $store = new Store([
                'name' => 'بقالة التجربة',
                'address' => 'غزة - شارع عمر المختار',
                'area' => 'غزة',
                'timezone' => Store::DEFAULT_TIMEZONE,
            ]);
            // Looks a month old; the trial is the guest's time and ends with the store.
            $store->created_at = now()->subDays(DemoStoreBuilder::DAYS + 1);
            $store->forceFill([
                'is_demo' => true,
                'trial_started_at' => now(),
                'trial_ends_at' => now()->addHours(max(1, (int) config('hisbah.demo.hours', 72))),
            ])->save();

            $owner = new User(['name' => 'ضيف']);
            $owner->store_id = $store->id;
            $owner->role = UserRole::OWNER;
            $owner->created_at = $store->created_at;
            $owner->save();

            (new DemoStoreBuilder($store, $owner))->build();

            return $owner->load('store');
        });
    }

    /** The guest left (logout): the store and everything in it goes now. */
    public function end(Store $store): void
    {
        if ($store->isDemo()) {
            $this->deletion->delete($store, null);
        }
    }

    /** Sample stores whose time is up. @return int how many were deleted */
    public function prune(): int
    {
        $deleted = 0;
        Store::query()->where('is_demo', true)->where('trial_ends_at', '<=', now())->orderBy('id')
            ->each(function (Store $store) use (&$deleted) {
                try {
                    $this->deletion->delete($store, null);
                    $deleted++;
                } catch (\Throwable $e) {
                    Log::warning('Demo store not pruned.', ['store_id' => $store->id, 'error' => $e->getMessage()]);
                }
            });

        return $deleted;
    }
}
