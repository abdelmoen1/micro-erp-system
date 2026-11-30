<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The customer's public debt statement link (/s/{token}, no sign-in). The link is found by the
 * SHA-256 of its token, so a copy of the database never opens a statement; the token itself is kept
 * encrypted with the app key only so the shop can send the same link again. Stopping the link
 * empties all three columns; renewing replaces them (the old link stops at once).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('customers', function (Blueprint $table) {
            $table->char('statement_token_hash', 64)->nullable()->unique();
            $table->text('statement_token')->nullable();
            $table->timestamp('statement_link_issued_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('customers', function (Blueprint $table) {
            $table->dropUnique(['statement_token_hash']);
            $table->dropColumn(['statement_token_hash', 'statement_token', 'statement_link_issued_at']);
        });
    }
};
