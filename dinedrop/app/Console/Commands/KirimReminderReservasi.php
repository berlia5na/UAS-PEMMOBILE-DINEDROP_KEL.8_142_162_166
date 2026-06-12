<?php

namespace App\Console\Commands;

use App\Mail\ReservasiReminder;
use App\Models\Reservasi;
use Carbon\Carbon;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

class KirimReminderReservasi extends Command
{
    protected $signature   = 'reservasi:kirim-reminder';
    protected $description = 'Kirim email reminder H-1 untuk reservasi besok';

    public function handle()
    {
        $besok = Carbon::tomorrow()->toDateString();

        $reservasi = Reservasi::with(['customer', 'meja', 'bundling'])
            ->where('tanggal', $besok)
            ->where('status', 'dikonfirmasi')
            ->get();

        foreach ($reservasi as $r) {
            Mail::to($r->customer->email)->send(new ReservasiReminder($r));
            $this->info('Reminder terkirim ke: ' . $r->customer->email);
        }

        $this->info('Total reminder terkirim: ' . $reservasi->count());
    }
}