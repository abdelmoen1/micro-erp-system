<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Full shop count (2026-11-29): a store back after weeks without the app (or any routine count)
 * counts its shelves product by product. Each count sets the product's stock to what is on the
 * shelf at once (an adjustment movement), so the shop keeps selling while it counts. Closing the
 * count can book the shortage as one sale for the gap. One open count per store.
 * - stock_counts: the session, the returning store's checklist (goods, debts) and, once closed,
 *   how the shortage was booked and its frozen totals.
 * - stock_count_lines: one row per counted product; `difference` adds up every correction the
 *   count made to it (a recount corrects again from the stock at that moment).
 * All additive: nothing existing changes.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stock_counts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('store_id')->constrained()->cascadeOnDelete();
            $table->string('kind', 16)->default('catch_up');
            $table->string('status', 16)->default('open');
            // The last sale the app had before the gap (the returning store's «since»).
            $table->date('gap_since')->nullable();
            $table->timestamp('goods_done_at')->nullable();
            $table->timestamp('debts_done_at')->nullable();
            $table->string('settlement', 16)->nullable();
            $table->date('sales_date')->nullable();
            $table->foreignId('invoice_id')->nullable()->constrained('invoices')->nullOnDelete();
            $table->decimal('shortage_value', 12, 2)->nullable();
            $table->decimal('shortage_cost', 12, 2)->nullable();
            $table->decimal('overage_value', 12, 2)->nullable();
            $table->decimal('sold_value', 12, 2)->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignId('closed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('closed_at')->nullable();
            $table->timestamps();
            $table->index(['store_id', 'status']);
        });

        Schema::create('stock_count_lines', function (Blueprint $table) {
            $table->id();
            $table->foreignId('stock_count_id')->constrained()->cascadeOnDelete();
            $table->foreignId('product_id')->constrained()->cascadeOnDelete();
            $table->decimal('stock_before', 12, 3);
            $table->decimal('counted', 12, 3);
            $table->decimal('difference', 12, 3)->default(0);
            // At close: a shortage booked as sold in the gap, or as lost (damaged, missing).
            $table->string('treatment', 8)->nullable();
            $table->foreignId('counted_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->unique(['stock_count_id', 'product_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('stock_count_lines');
        Schema::dropIfExists('stock_counts');
    }
};
