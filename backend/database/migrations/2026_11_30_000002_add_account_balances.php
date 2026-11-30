<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Account balances: a supplier paid by transfer names the store's account the money left
 * (as it was named then), and each account may start from what was in it before the app.
 * Additive only.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('supplier_payments', function (Blueprint $table) {
            $table->foreignId('receiving_account_id')->nullable()->after('method')
                ->constrained('receiving_accounts')->nullOnDelete();
            $table->string('account_snapshot_name')->nullable()->after('receiving_account_id');
            $table->string('account_snapshot_identifier')->nullable()->after('account_snapshot_name');
        });

        Schema::table('receiving_accounts', function (Blueprint $table) {
            $table->decimal('opening_balance', 12, 2)->default(0)->after('account_identifier');
        });
    }

    public function down(): void
    {
        Schema::table('receiving_accounts', function (Blueprint $table) {
            $table->dropColumn('opening_balance');
        });

        Schema::table('supplier_payments', function (Blueprint $table) {
            $table->dropConstrainedForeignId('receiving_account_id');
            $table->dropColumn(['account_snapshot_name', 'account_snapshot_identifier']);
        });
    }
};
