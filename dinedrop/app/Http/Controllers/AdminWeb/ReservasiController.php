<?php

namespace App\Http\Controllers\AdminWeb;

use App\Http\Controllers\Controller;
use App\Models\Reservasi;
use Illuminate\Http\Request;

class ReservasiController extends Controller
{
    public function index()
    {
        $reservasis = Reservasi::with(['customer', 'meja', 'bundling'])
            ->orderBy('tanggal', 'desc')
            ->orderBy('waktu_mulai', 'desc')
            ->get();
        return view('admin.reservasi.index', compact('reservasis'));
    }

    public function show(Reservasi $reservasi)
    {
        $reservasi->load(['customer', 'meja', 'bundling', 'payment']);
        return view('admin.reservasi.show', compact('reservasi'));
    }

    public function update(Request $request, Reservasi $reservasi)
    {
        $request->validate([
            'status' => 'required|in:menunggu,dikonfirmasi,selesai,dibatalkan,no_show',
            'catatan_admin' => 'nullable|string',
        ]);

        $reservasi->update($request->only(['status', 'catatan_admin']));

        return redirect()->route('admin.reservasi.show', $reservasi->id_reservasi)
            ->with('success', 'Status reservasi berhasil diperbarui.');
    }
}
