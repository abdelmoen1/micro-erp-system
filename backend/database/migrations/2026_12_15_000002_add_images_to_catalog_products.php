<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * A photo for a shared catalog item, set by the platform admin and shown in every store's app.
 * The bytes live in the database (Render's disk is wiped on every deploy), in their own table so
 * catalog lists never read them; the browser shrinks a photo before upload (a few tens of KB).
 * `image_updated_at` versions the public URL, so phones cache a photo until it changes.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('catalog_images', function (Blueprint $table) {
            $table->foreignId('catalog_product_id')->primary()->constrained('catalog_products')->cascadeOnDelete();
            $table->string('mime', 32);
            // Base64: the same text column on MySQL, TiDB and SQLite (tests); at most ~400 KB here.
            $table->mediumText('data');
            $table->foreignId('uploaded_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
        });

        Schema::table('catalog_products', function (Blueprint $table) {
            $table->timestamp('image_updated_at')->nullable()->after('unit');
        });
    }

    public function down(): void
    {
        Schema::table('catalog_products', function (Blueprint $table) {
            $table->dropColumn('image_updated_at');
        });
        Schema::dropIfExists('catalog_images');
    }
};
