<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('meja', function (Blueprint $table) {
            // Primary Key
            $table->id('id_meja');

            // Identitas Meja
            $table->integer('nomor_meja')->unique();
            $table->string('nama_meja', 50)->nullable();

            // Kapasitas & Lokasi
            $table->enum('kapasitas', ['2', '4', '6', '8', '10']);
            $table->enum('lokasi', ['indoor', 'outdoor', 'private_room'])->default('indoor');

            // Status Meja
            $table->enum('status', ['available', 'occupied', 'reserved', 'maintenance'])->default('available');

            // Informasi Tambahan
            $table->string('foto_meja')->nullable();
            $table->text('deskripsi')->nullable();
            $table->boolean('is_active')->default(true);

            // Timestamps
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('meja');
    }
};