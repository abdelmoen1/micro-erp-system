<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Flavours in the shared catalog: the platform admin puts «برنجلز بابريكا» under «برنجلز», so every
 * shop sells all of a group's barcodes as one product (one price, one stock). A flavour keeps its own
 * catalog row and barcode; only `flavour_of_id` points at the group's main item (one level deep).
 *
 * `product_barcodes.catalog_product_id` marks the extra barcodes the catalog gave a shop's product
 * (null for the ones the shop added itself), so ungrouping takes back only those.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('catalog_products', function (Blueprint $table) {
            $table->foreignId('flavour_of_id')->nullable()->after('unit')
                ->constrained('catalog_products')->nullOnDelete();
        });

        Schema::table('product_barcodes', function (Blueprint $table) {
            $table->foreignId('catalog_product_id')->nullable()->after('product_id')
                ->constrained('catalog_products')->nullOnDelete();
        });
    }

    public function down(): void
    {
        Schema::table('product_barcodes', function (Blueprint $table) {
            $table->dropConstrainedForeignId('catalog_product_id');
        });

        Schema::table('catalog_products', function (Blueprint $table) {
            $table->dropConstrainedForeignId('flavour_of_id');
        });
    }
};
