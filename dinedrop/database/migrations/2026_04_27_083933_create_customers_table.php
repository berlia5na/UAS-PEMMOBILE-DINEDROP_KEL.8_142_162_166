<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('customers', function (Blueprint $table) {
            // Primary Key
            $table->id('id_pengguna');

            // Data Identitas
            $table->string('nama', 100);
            $table->string('email', 150)->unique();
            $table->string('password');
            $table->string('no_hp', 15)->nullable();

            // Profil Tambahan
            $table->enum('gender', ['L', 'P'])->nullable();
            $table->date('tanggal_lahir')->nullable();
            $table->string('foto_profil')->nullable();

            // Status Akun
            $table->enum('status', ['aktif', 'nonaktif', 'banned'])->default('aktif');
            $table->boolean('email_verified')->default(false);
            $table->timestamp('email_verified_at')->nullable();

            // Token & Keamanan
            $table->string('remember_token', 100)->nullable();
            $table->string('reset_token')->nullable();
            $table->timestamp('reset_token_expires_at')->nullable();

            // Preferensi Notifikasi
            $table->boolean('notif_email')->default(true);
            $table->boolean('notif_reminder')->default(true);

            // Timestamps
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('customers');
    }
};