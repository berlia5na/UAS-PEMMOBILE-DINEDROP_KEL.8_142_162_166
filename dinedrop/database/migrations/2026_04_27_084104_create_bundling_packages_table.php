<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('bundling_packages', function (Blueprint $table) {
            // Primary Key
            $table->id('id_bundle');

            // Informasi Paket
            $table->string('nama_paket', 100);
            $table->text('deskripsi')->nullable();
            $table->string('foto_paket')->nullable();

            // Harga
            $table->decimal('harga_normal', 10, 2);
            $table->decimal('harga_diskon', 10, 2);
            $table->decimal('persentase_diskon', 5, 2)->nullable();

            // Kapasitas & Stok
            $table->integer('min_orang')->default(1);
            $table->integer('max_orang')->nullable();
            $table->integer('stok')->default(0);

            // Ketersediaan
            $table->boolean('is_active')->default(true);
            $table->date('berlaku_mulai')->nullable();
            $table->date('berlaku_sampai')->nullable();

            // Timestamps
            $table->timestamps();
            $table->softDeletes();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bundling_packages');
    }
};