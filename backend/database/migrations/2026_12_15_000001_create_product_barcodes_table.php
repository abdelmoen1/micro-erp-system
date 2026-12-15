<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Extra barcodes of a store's product: the flavours or colours of one item (Pringles, Number One
 * dark and plain…) that the shop sells as one product, with one price and one stock. Scanning any
 * of them finds the product. A barcode is used once per store, as a product's own barcode or as an
 * extra one (the app checks both tables). The shared catalog is not involved.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('product_barcodes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained('stores')->cascadeOnDelete();
            $table->foreignId('product_id')->constrained('products')->cascadeOnDelete();
            $table->string('barcode', 64);
            $table->timestamps();

            $table->unique(['store_id', 'barcode']);
            $table->index('barcode');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('product_barcodes');
    }
};
