<?php

use App\Models\User;
use App\Services\IdempotencyService;
use App\Services\StockService;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('idempotency:prune {--days=30}', function (IdempotencyService $service) {
    $days = max(30, (int) $this->option('days'));
    $deleted = $service->prune($days);
    $this->info("Pruned {$deleted} idempotency keys older than {$days} days.");
})->purpose('Delete idempotency keys older than the retention window (min 30 days)');

Schedule::command('idempotency:prune')->daily();

// Trial / subscription expiry notices: once per access period, when it enters the `expiring` window.
// The notice reaches the store as `lifecycle: expiring` + `days_left` in GET /subscription (app banner,
// website) and as an audit row; SMS/WhatsApp delivery needs a configured gateway (not wired).
Artisan::command('hisbah:subscription-reminders', function (\App\Services\AuditService $audit) {
    $sent = 0;
    \App\Models\Store::query()->real()->whereNull('deletion_scheduled_for')->where('status', \App\Models\Store::STATUS_ACTIVE)
        ->chunkById(200, function ($stores) use ($audit, &$sent) {
            foreach ($stores as $store) {
                $ends = $store->accessEndsAt();
                if ($store->lifecycle() !== \App\Models\Store::LIFECYCLE_EXPIRING || !$ends || $store->expiry_notice_for?->equalTo($ends)) {
                    continue;
                }
                $store->forceFill(['expiry_notice_for' => $ends])->save();
                $audit->record('subscription.expiring_notice', $store, ['state' => $store->subscriptionState(), 'ends_at' => $ends->toIso8601String()], null, $store->id);
                $sent++;
            }
        });
    $this->info("Expiry notices recorded: {$sent}.");
})->purpose('Record one expiry notice per store entering the expiring window');

// Owner-requested store closures whose grace period has ended (ACCOUNT_DELETION_PLAN.md).
Artisan::command('hisbah:process-deletions', function (\App\Services\AccountDeletionService $deletion) {
    $this->info('Stores deleted: ' . $deletion->processDue() . '.');
})->purpose('Delete stores whose owner-requested closure date has passed');

// Guest mode: sample stores whose time is up (the guest never came back to leave).
Artisan::command('hisbah:prune-demo-stores', function (\App\Services\Demo\DemoStoreService $demo) {
    $this->info('Demo stores deleted: ' . $demo->prune() . '.');
})->purpose('Delete guest sample stores whose time has ended');

Schedule::command('hisbah:prune-demo-stores')->hourly();
Schedule::command('hisbah:subscription-reminders')->hourly();
Schedule::command('hisbah:process-deletions')->hourly();

// US-0402 T-0402-4 (04 §stock invariant): read-only drift report; exit code 1 when any product drifts.
Artisan::command('hisbah:verify-stock {--store= : Only check this store id}', function (StockService $stock) {
    $drift = $stock->drift($this->option('store') ? (int) $this->option('store') : null);

    if ($drift === []) {
        $this->info('Stock OK: current_stock equals the sum of stock movements for every product.');

        return 0;
    }

    $this->table(['product_id', 'store_id', 'name', 'current_stock', 'movements_sum'], $drift);
    $this->error(count($drift) . ' product(s) drift from their stock movements.');

    return 1;
})->purpose('Check that products.current_stock equals the sum of their stock movements');

// US-0701 (D-10): read-only coverage report of the debts.customer_id backfill; exit code 1 on any gap.
Artisan::command('hisbah:verify-debts', function () {
    $total = DB::table('debts')->count();
    $matching = DB::table('debts')
        ->join('invoices', 'invoices.id', '=', 'debts.invoice_id')
        ->whereColumn('debts.customer_id', 'invoices.customer_id')
        ->count();
    $mismatched = DB::table('debts')
        ->join('invoices', 'invoices.id', '=', 'debts.invoice_id')
        ->whereColumn('debts.customer_id', '<>', 'invoices.customer_id')
        ->pluck('debts.id');
    $missing = DB::table('debts')->whereNull('customer_id')->pluck('id');

    $this->table(['debts', 'customer matches invoice', 'mismatched', 'without customer'], [
        [$total, $matching, $mismatched->count(), $missing->count()],
    ]);

    if ($matching === $total) {
        $this->info($total === 0 ? 'No debts to check.' : "Backfill complete: {$matching} of {$total} debts (100%).");

        return 0;
    }

    $this->error('Debts to review: ' . $mismatched->merge($missing)->unique()->implode(', '));

    return 1;
})->purpose('Report how many debts carry the same customer as their invoice (US-0701 backfill)');

// Platform owner dashboard: the only way to grant or revoke platform admin. It promotes an existing
// account (no account or password is ever created here), so run it on the server after signing up.
// --leave-store: the platform owner keeps only the /admin pages. Their account leaves its shop (the
// shop itself stays, with its data, until it is deleted from /admin) and signs in again everywhere.
Artisan::command('hisbah:platform-admin {phone : Mobile number of an existing account} {--revoke : Remove platform admin instead} {--leave-store : The platform admin keeps no shop of their own}', function () {
    $phone = \App\Support\PhoneNumber::normalize($this->argument('phone'));
    $user = $phone ? User::where('phone', $phone)->first() : null;

    if (!$user) {
        $this->error('No account uses that mobile number. Register it first, then run this command again.');

        return 1;
    }

    $grant = !$this->option('revoke');
    $leaveStore = (bool) $this->option('leave-store');

    if (!$grant && $leaveStore) {
        $this->error('--leave-store is for a platform admin; it cannot be combined with --revoke.');

        return 1;
    }

    if (!$grant && $user->store_id === null) {
        $this->error('This account has no store: revoking platform admin would leave it with nothing to open.');

        return 1;
    }

    if ($grant && !$user->isActive()) {
        $this->error('The account is deactivated; reactivate it before granting platform admin.');

        return 1;
    }

    $store = $leaveStore ? $user->store : null;
    // Active staff would be left in a shop with no owner. Stopped accounts cannot sign in, so they
    // stay with the shop (and go with it if it is deleted from /admin).
    if ($store && $store->users()->whereKeyNot($user->id)->where('status', User::STATUS_ACTIVE)->exists()) {
        $this->error("Store #{$store->id} has other active accounts. Stop or remove them (or transfer the store) before the platform admin leaves it.");

        return 1;
    }

    DB::transaction(function () use ($user, $grant, $leaveStore) {
        $user->forceFill(['is_platform_admin' => $grant]);
        if ($leaveStore) {
            $user->store_id = null;
        }
        $user->save();

        // Revoking, or leaving the shop, takes effect at once on every device.
        if (!$grant || $leaveStore) {
            $user->tokens()->delete();
        }
    });

    Log::notice($grant ? 'Platform admin granted.' : 'Platform admin revoked.', ['user_id' => $user->id, 'left_store_id' => $store?->id]);
    $this->info(($grant ? 'Granted' : 'Revoked') . " platform admin for user #{$user->id}.");
    if ($store) {
        $this->info("User #{$user->id} left store #{$store->id}; the store has no accounts now. Delete it from /admin if it is no longer needed.");
    } elseif ($leaveStore) {
        $this->info("User #{$user->id} already has no store.");
    }

    return 0;
})->purpose('Grant (or --revoke) platform admin for an existing account; --leave-store drops their own shop');
