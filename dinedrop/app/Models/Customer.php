<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Illuminate\Database\Eloquent\SoftDeletes;
use Laravel\Sanctum\HasApiTokens;

class Customer extends Authenticatable
{
    use HasApiTokens, Notifiable, SoftDeletes;

    protected $table = 'customers';
    protected $primaryKey = 'id_pengguna';

    protected $fillable = [
        'nama',
        'email',
        'password',
        'no_hp',
        'gender',
        'tanggal_lahir',
        'foto_profil',
        'status',
        'email_verified',
        'notif_email',
        'notif_reminder',
    ];

    protected $hidden = [
        'password',
        'remember_token',
        'reset_token',
    ];

    protected $casts = [
        'email_verified_at'      => 'datetime',
        'reset_token_expires_at' => 'datetime',
        'email_verified'         => 'boolean',
        'notif_email'            => 'boolean',
        'notif_reminder'         => 'boolean',
        'tanggal_lahir'          => 'date',
    ];
}