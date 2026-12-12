<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * The platform owner works only in the /admin pages and has no shop of their own
 * (`php artisan hisbah:platform-admin {phone} --leave-store`), so `users.store_id` may be empty.
 * Every store account still has one: registration, invitations and the `store` middleware set it
 * or require it.
 *
 * Platform-wide events (a store deleted, an SMS code issued by hand, a plan edited) used to sit in
 * the admin's own shop history. Without that shop they belong to no store, so `audit_logs.store_id`
 * is empty for them. Store events still always name their store.
 *
 * Each foreign key is dropped and added back so MySQL accepts the column change.
 */
return new class extends Migration
{
    /** table => what deleting the store does to its rows (unchanged by this migration). */
    private const COLUMNS = ['users' => 'cascade', 'audit_logs' => 'restrict'];

    public function up(): void
    {
        foreach (self::COLUMNS as $table => $onDelete) {
            $this->setNullable($table, $onDelete, true);
        }
    }

    public function down(): void
    {
        foreach (self::COLUMNS as $table => $onDelete) {
            if (DB::table($table)->whereNull('store_id')->exists()) {
                throw new RuntimeException("{$table} has rows without a store (the platform owner); they cannot go back under NOT NULL.");
            }
        }

        foreach (self::COLUMNS as $table => $onDelete) {
            $this->setNullable($table, $onDelete, false);
        }
    }

    private function setNullable(string $table, string $onDelete, bool $nullable): void
    {
        Schema::table($table, function (Blueprint $blueprint) {
            $blueprint->dropForeign(['store_id']);
        });
        Schema::table($table, function (Blueprint $blueprint) use ($onDelete, $nullable) {
            $blueprint->unsignedBigInteger('store_id')->nullable($nullable)->change();
            $blueprint->foreign('store_id')->references('id')->on('stores')->onDelete($onDelete);
        });
    }
};
