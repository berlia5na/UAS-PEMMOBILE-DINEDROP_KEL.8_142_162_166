<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Reservasi extends Model
{
    use SoftDeletes;

    protected $table = 'reservasi';
    protected $primaryKey = 'id_reservasi';

    protected $fillable = [
        'id_pengguna',
        'id_meja',
        'id_bundle',
        'tanggal',
        'waktu_mulai',
        'waktu_selesai',
        'jumlah_orang',
        'lokasi_meja',
        'request',
        'status',
        'kode_reservasi',
        'qr_code',
        'catatan_admin',
    ];

    protected $casts = [
        'tanggal' => 'date',
    ];

    // Relasi ke Customer
    public function customer()
    {
        return $this->belongsTo(Customer::class, 'id_pengguna', 'id_pengguna');
    }

    // Relasi ke Meja
    public function meja()
    {
        return $this->belongsTo(Meja::class, 'id_meja', 'id_meja');
    }

    // Relasi ke BundlingPackage
    public function bundling()
    {
        return $this->belongsTo(BundlingPackage::class, 'id_bundle', 'id_bundle');
    }

    // Tambahkan method ini di dalam class Reservasi
    public function payment()
    {
        return $this->hasOne(Payment::class, 'id_reservasi', 'id_reservasi');
    }
}