<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * 2.0 clothing shops (2026-12-19).
 *
 * - products.category: the shop's section (رجالي، نسائي، ولادي، أحذية…), free text the owner picks.
 * - products.season: صيفي / شتوي / كل المواسم, so the end-of-season sale can take a whole season.
 * - products.regular_price: the price before an end-of-season markdown (تصفية). Set while the
 *   product is marked down, null otherwise; ending the markdown puts it back as the selling price.
 *   The till keeps selling at selling_price, so no sale, return or sync path changes.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->string('category', 40)->nullable()->after('color');
            $table->string('season', 20)->nullable()->after('category');
            $table->decimal('regular_price', 12, 2)->nullable()->after('selling_price');

            $table->index(['store_id', 'category']);
        });
    }

    public function down(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->dropIndex(['store_id', 'category']);
            $table->dropColumn(['category', 'season', 'regular_price']);
        });
    }
};
