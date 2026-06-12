<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Meja extends Model
{
    protected $table = 'meja';
    protected $primaryKey = 'id_meja';

    protected $fillable = [
        'nomor_meja',
        'nama_meja',
        'kapasitas',
        'lokasi',
        'status',
        'foto_meja',
        'deskripsi',
        'is_active',
    ];

    protected $hidden = [
        'reservasi',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    // Relasi ke Reservasi
    public function reservasi()
    {
        return $this->hasMany(Reservasi::class, 'id_meja', 'id_meja');
    }
}