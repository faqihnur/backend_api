<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            // Add authentication-specific columns
            $table->string('auth_token')->nullable()->after('password');
            $table->timestamp('last_login')->nullable()->after('auth_token');
            $table->boolean('is_active')->default(true)->after('last_login');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['auth_token', 'last_login', 'is_active']);
        });
    }
};
