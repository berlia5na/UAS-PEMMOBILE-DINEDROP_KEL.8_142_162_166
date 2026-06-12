<?php

namespace App\Http\Controllers\AdminWeb;

use App\Http\Controllers\Controller;
use App\Models\Meja;
use App\Models\Reservasi;
use App\Models\Customer;
use App\Models\Payment;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index()
    {
        $stats = [
            'total_meja' => Meja::count(),
            'total_reservasi' => Reservasi::count(),
            'total_customer' => Customer::count(),
            'pending_payment' => Payment::where('status_pembayaran', 'menunggu')->count(),
            'total_pendapatan' => Payment::where('status_pembayaran', 'lunas')->sum('total_tagihan'),
        ];

        $recent_reservasi = Reservasi::with(['customer', 'meja'])
            ->orderBy('created_at', 'desc')
            ->limit(5)
            ->get();

        return view('admin.dashboard', compact('stats', 'recent_reservasi'));
    }
}
