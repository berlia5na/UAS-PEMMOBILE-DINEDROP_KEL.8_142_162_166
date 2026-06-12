<?php

namespace App\Http\Controllers;

use App\Models\Meja;
use Illuminate\Http\Request;

class MejaController extends Controller
{
    // GET /api/meja — list semua meja yang aktif
    public function index(Request $request)
    {
        $query = Meja::where('is_active', true);

        // Filter by lokasi (opsional)
        if ($request->has('lokasi')) {
            $query->where('lokasi', $request->lokasi);
        }

        // Filter by kapasitas (opsional)
        if ($request->has('kapasitas')) {
            $query->whereRaw('CAST(kapasitas AS CHAR) >= ?', [$request->kapasitas]);
        }

        // Filter by status (opsional)
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $meja = $query->orderBy('nomor_meja')->get();

        return response()->json([
            'message' => 'Data meja berhasil diambil',
            'data'    => $meja,
        ]);
    }

    // GET /api/meja/{id} — detail meja
    public function show($id)
    {
        $meja = Meja::where('id_meja', $id)
            ->where('is_active', true)
            ->first();

        if (! $meja) {
            return response()->json([
                'message' => 'Meja tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'message' => 'Detail meja',
            'data'    => $meja,
        ]);
    }
}