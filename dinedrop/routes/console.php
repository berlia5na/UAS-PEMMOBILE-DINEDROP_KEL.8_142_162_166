<?php

use Illuminate\Support\Facades\Schedule;

// Jalankan setiap hari jam 09.00 pagi
Schedule::command('reservasi:kirim-reminder')->dailyAt('09:00');