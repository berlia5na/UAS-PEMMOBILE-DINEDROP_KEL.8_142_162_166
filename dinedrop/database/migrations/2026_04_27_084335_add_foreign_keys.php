<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    // File ini HARUS jalan PALING TERAKHIR.
    // Semua tabel (customers, meja, bundling_packages, reservasi, payments)
    // wajib sudah dibuat sebelum file ini dijalankan.

    public function up(): void
    {
        // FK untuk tabel reservasi
        Schema::table('reservasi', function (Blueprint $table) {
            $table->foreign('id_pengguna')
                  ->references('id_pengguna')->on('customers')
                  ->onDelete('cascade');

            $table->foreign('id_meja')
                  ->references('id_meja')->on('meja')
                  ->onDelete('restrict');

            $table->foreign('id_bundle')
                  ->references('id_bundle')->on('bundling_packages')
                  ->onDelete('set null');
        });

        // FK untuk tabel payments
        Schema::table('payments', function (Blueprint $table) {
            $table->foreign('id_reservasi')
                  ->references('id_reservasi')->on('reservasi')
                  ->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            $table->dropForeign(['id_reservasi']);
        });

        Schema::table('reservasi', function (Blueprint $table) {
            $table->dropForeign(['id_pengguna']);
            $table->dropForeign(['id_meja']);
            $table->dropForeign(['id_bundle']);
        });
    }
};