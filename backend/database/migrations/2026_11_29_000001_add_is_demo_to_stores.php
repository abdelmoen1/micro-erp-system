<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Guest mode: a visitor tries the app in a store filled with sample data (DemoStoreService). The flag
 * keeps those stores out of the platform admin's counts and lists, and lets the hourly prune find
 * them once their time is up. Additive.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('stores', function (Blueprint $table) {
            $table->boolean('is_demo')->default(false)->after('status');
            $table->index(['is_demo', 'trial_ends_at']);
        });
    }

    public function down(): void
    {
        Schema::table('stores', function (Blueprint $table) {
            $table->dropIndex(['is_demo', 'trial_ends_at']);
            $table->dropColumn('is_demo');
        });
    }
};
