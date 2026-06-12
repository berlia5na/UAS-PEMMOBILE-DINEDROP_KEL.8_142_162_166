<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Reservasi;
use Illuminate\Http\Request;

class AdminReservasiController extends Controller
{
    // GET /api/admin/reservasi
    public function index(Request $request)
    {
        $query = Reservasi::with(['customer', 'meja', 'bundling', 'payment']);

        // Filter by status
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        // Filter by tanggal
        if ($request->has('tanggal')) {
            $query->where('tanggal', $request->tanggal);
        }

        $reservasi = $query->orderByDesc('created_at')->get();

        return response()->json([
            'message' => 'Data reservasi berhasil diambil',
            'data'    => $reservasi,
        ]);
    }

    // PUT /api/admin/reservasi/{id}/status — update status reservasi
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status'         => 'required|in:menunggu,dikonfirmasi,selesai,dibatalkan,no_show',
            'catatan_admin'  => 'nullable|string|max:500',
        ]);

        $reservasi = Reservasi::findOrFail($id);

        $reservasi->update([
            'status'        => $request->status,
            'catatan_admin' => $request->catatan_admin,
        ]);

        return response()->json([
            'message' => 'Status reservasi berhasil diperbarui',
            'data'    => $reservasi->load(['customer', 'meja']),
        ]);
    }

    // GET /api/admin/dashboard — statistik
    public function dashboard()
    {
        $today = now()->toDateString();

        return response()->json([
            'message' => 'Data dashboard',
            'data'    => [
                'total_reservasi_hari_ini' => Reservasi::where('tanggal', $today)->count(),
                'menunggu'                 => Reservasi::where('status', 'menunggu')->count(),
                'dikonfirmasi'             => Reservasi::where('status', 'dikonfirmasi')->count(),
                'selesai'                  => Reservasi::where('status', 'selesai')->count(),
                'dibatalkan'               => Reservasi::where('status', 'dibatalkan')->count(),
                'no_show'                  => Reservasi::where('status', 'no_show')->count(),
            ],
        ]);
    }
}