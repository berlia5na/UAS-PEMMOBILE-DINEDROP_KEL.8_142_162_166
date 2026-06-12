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
        Schema::create('payments', function (Blueprint $table) {
            // Primary Key
            $table->id('id_payment');

            // Foreign Key Column
            $table->unsignedBigInteger('id_reservasi');

            // Informasi Pembayaran
            $table->string('kode_pembayaran', 30)->unique();
            $table->decimal('jumlah_dp', 10, 2);
            $table->decimal('total_tagihan', 10, 2);
            $table->decimal('sisa_tagihan', 10, 2)->nullable();

            // Metode & Status
            $table->enum('metode_pembayaran', [
                'transfer_bank',
                'virtual_account',
                'e_wallet',
                'qris',
                'tunai'
            ]);

            $table->enum('status_pembayaran', [
                'menunggu',
                'dp_dibayar',
                'lunas',
                'gagal',
                'refund'
            ])->default('menunggu');

            // Bukti & Referensi
            $table->string('bukti_pembayaran')->nullable();
            $table->string('referensi_eksternal')->nullable();
            $table->text('catatan')->nullable();

            // Waktu Transaksi
            $table->timestamp('tanggal_pembayaran')->nullable();
            $table->timestamp('batas_pembayaran')->nullable();

            // Timestamps
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payments');
    }
};