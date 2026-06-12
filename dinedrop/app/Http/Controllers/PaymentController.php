<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Models\Reservasi;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Carbon\Carbon;

class PaymentController extends Controller
{
    // POST /api/payment — buat payment (DP) setelah reservasi dibuat
    public function store(Request $request)
    {
        $request->validate([
            'id_reservasi'      => 'required|exists:reservasi,id_reservasi',
            'metode_pembayaran' => 'required|in:transfer_bank,virtual_account,e_wallet,qris,tunai',
            'total_tagihan'     => 'required|numeric|min:1',
            'jumlah_dp'         => 'required|numeric|min:1',
            'catatan'           => 'nullable|string|max:500',
        ]);

        // Pastikan reservasi milik customer yang login
        $reservasi = Reservasi::where('id_reservasi', $request->id_reservasi)
            ->where('id_pengguna', $request->user()->id_pengguna)
            ->first();

        if (! $reservasi) {
            return response()->json([
                'message' => 'Reservasi tidak ditemukan',
            ], 404);
        }

        // Cek reservasi statusnya masih menunggu
        if ($reservasi->status !== 'menunggu') {
            return response()->json([
                'message' => 'Reservasi sudah diproses, tidak bisa membuat payment baru',
            ], 422);
        }

        // Cek apakah sudah ada payment untuk reservasi ini
        $existingPayment = Payment::where('id_reservasi', $request->id_reservasi)
            ->whereNotIn('status_pembayaran', ['gagal', 'refund'])
            ->first();

        if ($existingPayment) {
            return response()->json([
                'message' => 'Payment untuk reservasi ini sudah ada',
                'data'    => $existingPayment,
            ], 409);
        }

        // Validasi DP minimal 30% dari total tagihan
        $minDp = $request->total_tagihan * 0.3;
        if ($request->jumlah_dp < $minDp) {
            return response()->json([
                'message' => 'Minimum DP adalah 30% dari total tagihan (Rp ' . number_format($minDp, 0, ',', '.') . ')',
            ], 422);
        }

        $payment = Payment::create([
            'id_reservasi'      => $request->id_reservasi,
            'kode_pembayaran'   => 'PAY-' . strtoupper(Str::random(10)),
            'jumlah_dp'         => $request->jumlah_dp,
            'total_tagihan'     => $request->total_tagihan,
            'sisa_tagihan'      => $request->total_tagihan - $request->jumlah_dp,
            'metode_pembayaran' => $request->metode_pembayaran,
            'status_pembayaran' => 'menunggu',
            'catatan'           => $request->catatan,
            // Batas pembayaran 24 jam dari sekarang
            'batas_pembayaran'  => Carbon::now()->addHours(24),
        ]);

        return response()->json([
            'message' => 'Payment berhasil dibuat, selesaikan pembayaran sebelum ' .
                         Carbon::now()->addHours(24)->format('d M Y H:i'),
            'data'    => $payment->load('reservasi'),
        ], 201);
    }

    // POST /api/payment/{id}/upload — upload bukti pembayaran
    public function uploadBukti(Request $request, $id)
    {
        $request->validate([
            'bukti_pembayaran' => 'required|image|mimes:jpg,jpeg,png|max:2048',
        ]);

        $payment = Payment::where('id_payment', $id)
            ->whereHas('reservasi', function ($q) use ($request) {
                $q->where('id_pengguna', $request->user()->id_pengguna);
            })
            ->first();

        if (! $payment) {
            return response()->json(['message' => 'Payment tidak ditemukan'], 404);
        }

        if (! in_array($payment->status_pembayaran, ['menunggu'])) {
            return response()->json([
                'message' => 'Payment sudah diproses, tidak bisa upload bukti baru',
            ], 422);
        }

        // Simpan file bukti pembayaran
        $path = $request->file('bukti_pembayaran')->store('bukti_pembayaran', 'public');

        $payment->update([
            'bukti_pembayaran'   => $path,
            'status_pembayaran'  => 'dp_dibayar',
            'tanggal_pembayaran' => Carbon::now(),
        ]);

        // Update status reservasi menjadi dikonfirmasi
        $payment->reservasi->update(['status' => 'dikonfirmasi']);

        return response()->json([
            'message' => 'Bukti pembayaran berhasil diupload, reservasi dikonfirmasi',
            'data'    => $payment->load('reservasi'),
        ]);
    }

    // GET /api/payment/{id} — detail payment
    public function show(Request $request, $id)
    {
        $payment = Payment::where('id_payment', $id)
            ->whereHas('reservasi', function ($q) use ($request) {
                $q->where('id_pengguna', $request->user()->id_pengguna);
            })
            ->with('reservasi')
            ->first();

        if (! $payment) {
            return response()->json(['message' => 'Payment tidak ditemukan'], 404);
        }

        return response()->json([
            'message' => 'Detail payment',
            'data'    => $payment,
        ]);
    }

    // GET /api/payment — list semua payment milik customer
    public function index(Request $request)
    {
        $payments = Payment::whereHas('reservasi', function ($q) use ($request) {
                $q->where('id_pengguna', $request->user()->id_pengguna);
            })
            ->with('reservasi')
            ->orderByDesc('created_at')
            ->get();

        return response()->json([
            'message' => 'Data payment berhasil diambil',
            'data'    => $payments,
        ]);
    }
}