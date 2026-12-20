<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Version 2.0 (2026-12-16): one app for more kinds of shop.
 *
 * - stores.business_type: what the shop sells (grocery, pharmacy, clothing…). The owner picks it
 *   when the store is created and may change it in the settings; it only switches screens on/off.
 * - products.generic_name: a medicine's active ingredient (المادة الفعالة), searched like the name.
 * - products.size / color / variant_of: a clothing model's sizes and colours. Each size+colour is
 *   its own product row (own barcode, price, stock), so selling, stock and sync stay per product;
 *   variant_of points at the first product of the model so the app can show them as one grid.
 * - product_batches: what arrived with which expiry date. The quantity is what came in; what is
 *   left of each batch is worked out from the stock (first to expire, first sold), so no sale,
 *   return or count path changes.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('stores', function (Blueprint $table) {
            $table->string('business_type', 20)->default('grocery')->after('name');
        });

        Schema::table('products', function (Blueprint $table) {
            $table->string('generic_name')->nullable()->after('name');
            $table->string('size', 16)->nullable()->after('generic_name');
            $table->string('color', 32)->nullable()->after('size');
            $table->foreignId('variant_of')->nullable()->after('catalog_product_id')
                ->constrained('products')->nullOnDelete();
        });

        Schema::create('product_batches', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained('stores')->cascadeOnDelete();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->date('expiry_date');
            $table->decimal('quantity', 12, 3);
            $table->foreignId('purchase_invoice_id')->nullable()->constrained('purchase_invoices')->nullOnDelete();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();

            $table->index(['store_id', 'expiry_date']);
            $table->index(['product_id', 'expiry_date']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('product_batches');

        Schema::table('products', function (Blueprint $table) {
            $table->dropConstrainedForeignId('variant_of');
            $table->dropColumn(['generic_name', 'size', 'color']);
        });

        Schema::table('stores', function (Blueprint $table) {
            $table->dropColumn('business_type');
        });
    }
};
