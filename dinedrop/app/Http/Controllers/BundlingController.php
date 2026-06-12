<?php

namespace App\Http\Controllers;

use App\Models\BundlingPackage;
use Illuminate\Http\Request;
use Carbon\Carbon;

class BundlingController extends Controller
{
    // GET /api/bundling — list semua paket bundling yang aktif
    public function index(Request $request)
    {
        $query = BundlingPackage::where('is_active', true)
            ->where(function ($q) {
                $today = Carbon::today();
                $q->whereNull('berlaku_mulai')
                  ->orWhere('berlaku_mulai', '<=', $today);
            })
            ->where(function ($q) {
                $today = Carbon::today();
                $q->whereNull('berlaku_sampai')
                  ->orWhere('berlaku_sampai', '>=', $today);
            });

        // Filter by jumlah orang (opsional)
        if ($request->has('jumlah_orang')) {
            $query->where('min_orang', '<=', $request->jumlah_orang)
                  ->where(function ($q) use ($request) {
                      $q->whereNull('max_orang')
                        ->orWhere('max_orang', '>=', $request->jumlah_orang);
                  });
        }

        // Filter by stok tersedia (opsional)
        if ($request->has('tersedia') && $request->tersedia == true) {
            $query->where('stok', '>', 0);
        }

        $bundling = $query->orderBy('harga_diskon')->get();

        return response()->json([
            'message' => 'Data paket bundling berhasil diambil',
            'data'    => $bundling,
        ]);
    }

    // GET /api/bundling/{id} — detail paket bundling
    public function show($id)
    {
        $bundling = BundlingPackage::where('id_bundle', $id)
            ->where('is_active', true)
            ->first();

        if (! $bundling) {
            return response()->json([
                'message' => 'Paket bundling tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'message' => 'Detail paket bundling',
            'data'    => $bundling,
        ]);
    }
}