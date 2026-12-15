<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The big case (طرد) a distributor delivers: `case_size` cartons in one case, each carton
 * `pack_size` pieces. Stock stays in pieces. A delivery line may come by the case and is priced per
 * case (`case_price`); `buy_price` stays the price of one carton, so the carton-based reads
 * (returns, the supplier's price history) are unchanged.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->unsignedInteger('case_size')->nullable()->after('pack_price');
        });

        Schema::table('purchase_items', function (Blueprint $table) {
            $table->unsignedInteger('cases')->nullable()->after('cartons');
            $table->unsignedInteger('case_size')->nullable()->after('cases');
            $table->decimal('case_price', 12, 2)->nullable()->after('buy_price');
        });
    }

    public function down(): void
    {
        Schema::table('purchase_items', function (Blueprint $table) {
            $table->dropColumn(['cases', 'case_size', 'case_price']);
        });

        Schema::table('products', function (Blueprint $table) {
            $table->dropColumn('case_size');
        });
    }
};
