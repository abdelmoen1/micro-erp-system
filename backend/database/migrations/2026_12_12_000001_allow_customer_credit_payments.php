<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * A customer may pay more than they owe. The extra is a payment with no debt: real money taken in,
 * kept as the customer's credit until a later debt uses it (CustomerCreditService). Nothing is
 * backfilled; every existing payment keeps its debt.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            $table->unsignedBigInteger('debt_id')->nullable()->change();
            $table->index(['customer_id', 'is_reversed']);
        });
    }

    public function down(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            $table->dropIndex(['customer_id', 'is_reversed']);
            $table->unsignedBigInteger('debt_id')->nullable(false)->change();
        });
    }
};
