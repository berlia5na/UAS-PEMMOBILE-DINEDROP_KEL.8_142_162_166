<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Payment extends Model
{
    use SoftDeletes;

    protected $table = 'payments';
    protected $primaryKey = 'id_payment';
    protected $hidden = ['reservasi'];

    protected $fillable = [
        'id_reservasi',
        'kode_pembayaran',
        'jumlah_dp',
        'total_tagihan',
        'sisa_tagihan',
        'metode_pembayaran',
        'status_pembayaran',
        'bukti_pembayaran',
        'referensi_eksternal',
        'catatan',
        'tanggal_pembayaran',
        'batas_pembayaran',
    ];

    protected $casts = [
        'jumlah_dp'          => 'decimal:2',
        'total_tagihan'      => 'decimal:2',
        'sisa_tagihan'       => 'decimal:2',
        'tanggal_pembayaran' => 'datetime',
        'batas_pembayaran'   => 'datetime',
    ];

    // Relasi ke Reservasi
    public function reservasi()
    {
        return $this->belongsTo(Reservasi::class, 'id_reservasi', 'id_reservasi');
    }
}