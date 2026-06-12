<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // PENTING: FK constraint TIDAK ditulis di sini.
    // Semua FK ada di file 000006_add_foreign_keys.php
    // agar tidak bentrok dengan urutan migrate.

    public function up(): void
    {
        Schema::create('reservasi', function (Blueprint $table) {
            // Primary Key
            $table->id('id_reservasi');

            // Foreign Key Columns
            $table->unsignedBigInteger('id_pengguna');
            $table->unsignedBigInteger('id_meja');
            $table->unsignedBigInteger('id_bundle')->nullable();

            // Detail Reservasi
            $table->date('tanggal');
            $table->time('waktu_mulai');
            $table->time('waktu_selesai');
            $table->integer('jumlah_orang');
            $table->enum('lokasi_meja', ['indoor', 'outdoor', 'private_room'])->default('indoor');
            $table->text('request')->nullable();

            // Status
            $table->enum('status', [
                'menunggu',
                'dikonfirmasi',
                'selesai',
                'dibatalkan',
                'no_show'
            ])->default('menunggu');

            // Kode & QR
            $table->string('kode_reservasi', 20)->unique();
            $table->string('qr_code')->nullable();

            // Catatan
            $table->text('catatan_admin')->nullable();

            // Timestamps
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reservasi');
    }
};