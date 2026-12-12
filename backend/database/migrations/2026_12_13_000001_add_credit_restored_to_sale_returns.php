<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Goods returned from a sale the customer's credit paid go back to that credit, not out of the
 * till: `credit_restored` is that part of the return, next to `debt_reduction` (what came off the
 * debt) and `refund_amount` (cash). Existing returns had none.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('sale_returns', function (Blueprint $table) {
            $table->decimal('credit_restored', 10, 2)->default(0)->after('debt_reduction');
        });
    }

    public function down(): void
    {
        Schema::table('sale_returns', function (Blueprint $table) {
            $table->dropColumn('credit_restored');
        });
    }
};
