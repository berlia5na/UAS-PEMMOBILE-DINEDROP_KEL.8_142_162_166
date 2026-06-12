<?php

namespace App\Http\Controllers\AdminWeb;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    public function index()
    {
        $payments = Payment::with(['reservasi.customer'])
            ->orderBy('created_at', 'desc')
            ->get();
        return view('admin.payment.index', compact('payments'));
    }

    public function show(Payment $payment)
    {
        $payment->load(['reservasi.customer', 'reservasi.meja']);
        return view('admin.payment.show', compact('payment'));
    }

    public function update(Request $request, Payment $payment)
    {
        $request->validate([
            'status_pembayaran' => 'required|in:menunggu,dp_dibayar,lunas,dibatalkan,kadaluarsa',
            'catatan' => 'nullable|string',
        ]);

        $payment->update($request->only(['status_pembayaran', 'catatan']));

        // Jika payment lunas/dp_dibayar, otomatis update status reservasi ke dikonfirmasi
        if (in_array($request->status_pembayaran, ['dp_dibayar', 'lunas'])) {
            $payment->reservasi->update(['status' => 'dikonfirmasi']);
        }

        return redirect()->route('admin.payment.show', $payment->id_payment)
            ->with('success', 'Status pembayaran berhasil diperbarui.');
    }
}
