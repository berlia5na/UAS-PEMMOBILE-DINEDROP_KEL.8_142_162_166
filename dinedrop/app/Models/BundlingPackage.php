<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class BundlingPackage extends Model
{
    use SoftDeletes;

    protected $table = 'bundling_packages';
    protected $primaryKey = 'id_bundle';

    protected $fillable = [
        'nama_paket',
        'deskripsi',
        'foto_paket',
        'harga_normal',
        'harga_diskon',
        'persentase_diskon',
        'min_orang',
        'max_orang',
        'stok',
        'is_active',
        'berlaku_mulai',
        'berlaku_sampai',
    ];

    protected $hidden = [
        'reservasi',
    ];

    protected $casts = [
        'harga_normal'      => 'decimal:2',
        'harga_diskon'      => 'decimal:2',
        'persentase_diskon' => 'decimal:2',
        'is_active'         => 'boolean',
        'berlaku_mulai'     => 'date',
        'berlaku_sampai'    => 'date',
    ];

    // Relasi ke Reservasi
    public function reservasi()
    {
        return $this->hasMany(Reservasi::class, 'id_bundle', 'id_bundle');
    }
}