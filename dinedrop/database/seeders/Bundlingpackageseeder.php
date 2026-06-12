<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class BundlingPackageSeeder extends Seeder
{
    /**
     * Paket bundling DINEDROP dirancang sesuai konsep proposal:
     * - Meningkatkan average order value 30-40%
     * - Target pelanggan: mahasiswa & pekerja muda Surabaya usia 18-35 tahun
     * - Menu diambil dari restoran SORA, menu Ramadan Ala Carte, Gaman Coffee, dan minuman
     * - Setiap paket = 1 main dish + 1 minuman (atau lebih), dikemas dengan harga diskon
     */
    public function run(): void
    {
        $packages = [
            // ── PAKET SOLO (1 orang) ─────────────────────────────────────────────
            [
                'nama_paket'        => 'Paket Solo Chicken Nanban',
                'deskripsi'         => 'Nikmati Chicken Nanban — ayam goreng khas Jepang renyah di luar juicy di dalam — lengkap dengan 1 minuman pilihan. Paket hemat untuk kamu yang makan sendiri tapi tetap mau puas!',
                'harga_normal'      => 55000.00,
                'harga_diskon'      => 45000.00,
                'persentase_diskon' => 18.18,
                'min_orang'         => 1,
                'max_orang'         => 1,
                'stok'              => 20,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Solo Ayam Goreng Sereh',
                'deskripsi'         => 'Ayam Goreng Sereh Siliwangi yang golden crispy dengan aroma sereh segar, dipadukan 1 es minuman. Cocok untuk makan siang atau makan malam solo yang menyenangkan.',
                'harga_normal'      => 55000.00,
                'harga_diskon'      => 47000.00,
                'persentase_diskon' => 14.55,
                'min_orang'         => 1,
                'max_orang'         => 1,
                'stok'              => 20,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Solo Baba Hainan Chicken Rice',
                'deskripsi'         => 'Baba Hainan Chicken Rice — nasi wangi dengan ayam rebus tender dan sup gurih — hadir dalam paket lengkap dengan 1 minuman segar. Pilihan sempurna untuk makan siang yang ringan tapi bernutrisi.',
                'harga_normal'      => 60000.00,
                'harga_diskon'      => 50000.00,
                'persentase_diskon' => 16.67,
                'min_orang'         => 1,
                'max_orang'         => 1,
                'stok'              => 15,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],

            // ── PAKET BERDUA (2 orang) ───────────────────────────────────────────
            [
                'nama_paket'        => 'Paket Date Night Chicken Teriyaki',
                'deskripsi'         => 'Paket romantis untuk berdua: 2 porsi Chicken Teriyaki dengan saus manis gurih khas Jepang, ditambah 2 minuman pilihan. Diskon spesial buat kamu yang makan berdua di DINEDROP!',
                'harga_normal'      => 110000.00,
                'harga_diskon'      => 88000.00,
                'persentase_diskon' => 20.00,
                'min_orang'         => 2,
                'max_orang'         => 2,
                'stok'              => 15,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Berdua Ayam Bakar & Hainan',
                'deskripsi'         => 'Combo duo terbaik: 1 porsi Ayam Bakar Mas Dan yang perfectly glazed dan 1 porsi Baba Hainan Chicken Rice, plus 2 minuman bebas pilih. Hemat 25% dibanding pesan satuan!',
                'harga_normal'      => 115000.00,
                'harga_diskon'      => 86000.00,
                'persentase_diskon' => 25.22,
                'min_orang'         => 2,
                'max_orang'         => 2,
                'stok'              => 15,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Berdua Sambal Korek & Mandarin',
                'deskripsi'         => 'Untuk yang suka pedas! 1 porsi Chicken Sambal Korek yang segar pedas dan 1 porsi Ayam Mandarin sweet-savory, hadir bersama 2 es minuman. Cocok buat teman nongkrong berdua.',
                'harga_normal'      => 105000.00,
                'harga_diskon'      => 82000.00,
                'persentase_diskon' => 21.90,
                'min_orang'         => 2,
                'max_orang'         => 2,
                'stok'              => 15,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],

            // ── PAKET KELUARGA (4 orang) ─────────────────────────────────────────
            [
                'nama_paket'        => 'Paket Keluarga Nasi Iga Maranggi',
                'deskripsi'         => 'Paket makan keluarga 4 orang: 2 porsi Nasi Iga Maranggi, 1 porsi Nasi Bumbu Ireng Suramadu Bebek Goreng, 1 porsi Mie Goreng Jawani Seafood, plus 4 minuman pilihan. Hemat hingga 30%!',
                'harga_normal'      => 320000.00,
                'harga_diskon'      => 224000.00,
                'persentase_diskon' => 30.00,
                'min_orang'         => 3,
                'max_orang'         => 4,
                'stok'              => 10,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Keluarga Nasi Soto Betawi',
                'deskripsi'         => 'Hangatnya bersama keluarga! Paket 4 orang: 2 porsi Nasi Soto Betawi Daging, 1 porsi Nasi Raja Spesial, 1 porsi Grilled Chicken Chop, plus 4 minuman. Sajian lengkap untuk momen kebersamaan.',
                'harga_normal'      => 300000.00,
                'harga_diskon'      => 210000.00,
                'persentase_diskon' => 30.00,
                'min_orang'         => 3,
                'max_orang'         => 4,
                'stok'              => 10,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],

            // ── PAKET ROMBONGAN (6-8 orang) ──────────────────────────────────────
            [
                'nama_paket'        => 'Paket Gathering Nasi Raja Premium',
                'deskripsi'         => 'Paket gathering 6 orang: 3 porsi Nasi Raja Spesial, 2 porsi Nasi Ratu Daging, 1 porsi Nasi Bumbu Ireng Bebek Goreng, plus 6 minuman. Cocok untuk arisan, reuni, atau makan bareng teman kantor!',
                'harga_normal'      => 480000.00,
                'harga_diskon'      => 336000.00,
                'persentase_diskon' => 30.00,
                'min_orang'         => 5,
                'max_orang'         => 6,
                'stok'              => 8,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Paket Ulang Tahun 8 Orang',
                'deskripsi'         => 'Rayakan momen spesialmu! Paket 8 orang: 4 porsi Ayam Bakar Mas Dan, 2 porsi Chicken Blackpepper Moza, 2 porsi Chicken Butter Sauce, plus 8 minuman dan 1 dessert gratis. Diskon 35% khusus reservasi birthday!',
                'harga_normal'      => 700000.00,
                'harga_diskon'      => 455000.00,
                'persentase_diskon' => 35.00,
                'min_orang'         => 6,
                'max_orang'         => 8,
                'stok'              => 5,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],

            // ── PAKET CORPORATE / PRIVATE ROOM (10 orang) ───────────────────────
            [
                'nama_paket'        => 'Paket Corporate Dinner 10 Orang',
                'deskripsi'         => 'Paket eksklusif untuk private room 10 orang: 5 porsi Nasi Sate Ayam Ala Maari, 3 porsi Nasi Iga Maranggi, 2 porsi Nasi Raja Daging, plus 10 minuman premium (Iced Boba Coffee / Iced Matcha Pumpkin). Layanan prioritas & QR konfirmasi instan.',
                'harga_normal'      => 1050000.00,
                'harga_diskon'      => 682000.00,
                'persentase_diskon' => 35.05,
                'min_orang'         => 8,
                'max_orang'         => 10,
                'stok'              => 3,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],

            // ── PAKET MINUMAN SPESIAL (add-on bundling) ──────────────────────────
            [
                'nama_paket'        => 'Coffee Bundle — Iced Signature Duo',
                'deskripsi'         => 'Add-on minuman spesial: 1 Iced Caramel White Milk + 1 Iced Chocolate Kabocha. Tambahkan ke paket makanan apapun untuk melengkapi pengalaman dining di DINEDROP. Hemat 20% vs beli satuan.',
                'harga_normal'      => 67500.00,
                'harga_diskon'      => 54000.00,
                'persentase_diskon' => 20.00,
                'min_orang'         => 1,
                'max_orang'         => 2,
                'stok'              => 30,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
            [
                'nama_paket'        => 'Drinks for 4 — Group Beverage Bundle',
                'deskripsi'         => 'Paket minuman untuk 4 orang: 2 Iced Zebra Latte + 1 Iced Matcha Pumpkin + 1 Iced Boba Coffee with Cream Oreo. Cocok sebagai add-on untuk paket makan keluarga. Hemat 25%!',
                'harga_normal'      => 128000.00,
                'harga_diskon'      => 96000.00,
                'persentase_diskon' => 25.00,
                'min_orang'         => 3,
                'max_orang'         => 4,
                'stok'              => 20,
                'is_active'         => true,
                'berlaku_mulai'     => Carbon::now()->toDateString(),
                'berlaku_sampai'    => null,
                'created_at'        => Carbon::now(),
                'updated_at'        => Carbon::now(),
            ],
        ];

        DB::table('bundling_packages')->insert($packages);
    }
}