<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * A transfer sale is final at the till again (no waiting suspended invoice): the store's account
 * the money went to is kept on the sale itself, named as it was then. Additive.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->foreignId('receiving_account_id')->nullable()->after('payment_method')
                ->constrained('receiving_accounts')->nullOnDelete();
            $table->string('account_snapshot_name')->nullable()->after('receiving_account_id');
            $table->string('account_snapshot_identifier')->nullable()->after('account_snapshot_name');
        });
    }

    public function down(): void
    {
        Schema::table('invoices', function (Blueprint $table) {
            $table->dropConstrainedForeignId('receiving_account_id');
            $table->dropColumn(['account_snapshot_name', 'account_snapshot_identifier']);
        });
    }
};
