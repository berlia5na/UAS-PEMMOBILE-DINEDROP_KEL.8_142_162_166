<?php

namespace App\Http\Controllers;

use App\Mail\ReservasiKonfirmasi;
use App\Models\Meja;
use App\Models\Reservasi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

class ReservasiController extends Controller
{
    // GET /api/reservasi — list reservasi milik customer yang login
    public function index(Request $request)
    {
        $reservasi = Reservasi::with(['meja', 'bundling'])
            ->where('id_pengguna', $request->user()->id_pengguna)
            ->orderByDesc('tanggal')
            ->get();

        return response()->json([
            'message' => 'Data reservasi berhasil diambil',
            'data'    => $reservasi,
        ]);
    }

    // POST /api/reservasi — buat reservasi baru
    public function store(Request $request)
    {
        $request->validate([
            'id_meja'       => 'required|exists:meja,id_meja',
            'id_bundle'     => 'nullable|exists:bundling_packages,id_bundle',
            'tanggal'       => 'required|date|after_or_equal:today',
            'waktu_mulai'   => 'required|date_format:H:i',
            'waktu_selesai' => 'required|date_format:H:i|after:waktu_mulai',
            'jumlah_orang'  => 'required|integer|min:1|max:50',
            'lokasi_meja'   => 'nullable|in:indoor,outdoor,private_room',
            'request'       => 'nullable|string|max:500',
        ]);

        // Cek apakah meja tersedia di tanggal & waktu tersebut
        $bentrok = Reservasi::where('id_meja', $request->id_meja)
            ->where('tanggal', $request->tanggal)
            ->whereNotIn('status', ['dibatalkan', 'no_show'])
            ->where(function ($query) use ($request) {
                $query->whereBetween('waktu_mulai', [$request->waktu_mulai, $request->waktu_selesai])
                      ->orWhereBetween('waktu_selesai', [$request->waktu_mulai, $request->waktu_selesai])
                      ->orWhere(function ($q) use ($request) {
                          $q->where('waktu_mulai', '<=', $request->waktu_mulai)
                            ->where('waktu_selesai', '>=', $request->waktu_selesai);
                      });
            })
            ->exists();

        if ($bentrok) {
            return response()->json([
                'message' => 'Meja sudah dipesan pada waktu tersebut. Pilih meja atau waktu lain.',
            ], 409);
        }

        // Generate kode reservasi unik
        $kode = 'DD-' . strtoupper(Str::random(8));

        $reservasi = Reservasi::create([
            'id_pengguna'    => $request->user()->id_pengguna,
            'id_meja'        => $request->id_meja,
            'id_bundle'      => $request->id_bundle,
            'tanggal'        => $request->tanggal,
            'waktu_mulai'    => $request->waktu_mulai,
            'waktu_selesai'  => $request->waktu_selesai,
            'jumlah_orang'   => $request->jumlah_orang,
            'lokasi_meja'    => $request->lokasi_meja ?? 'indoor',
            'request'        => $request->input('request'),
            'status'         => 'menunggu',
            'kode_reservasi' => $kode,
        ]);

        // Kirim email konfirmasi (Dimatikan sementara agar stabil)
        /*
        Mail::to($request->user()->email)->send(
            new ReservasiKonfirmasi($reservasi->load(['meja', 'bundling', 'customer']))
        );
        */

        return response()->json([
            'message' => 'Reservasi berhasil dibuat',
            'data'    => $reservasi->load(['meja', 'bundling']),
        ], 201);
    }

    // GET /api/reservasi/{id} — detail reservasi
    public function show(Request $request, $id)
    {
        $reservasi = Reservasi::with(['meja', 'bundling'])
            ->where('id_reservasi', $id)
            ->where('id_pengguna', $request->user()->id_pengguna)
            ->first();

        if (! $reservasi) {
            return response()->json([
                'message' => 'Reservasi tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'message' => 'Detail reservasi',
            'data'    => $reservasi,
        ]);
    }

    // PUT /api/reservasi/{id} — ubah jadwal reservasi
    public function update(Request $request, $id)
    {
        $reservasi = Reservasi::where('id_reservasi', $id)
            ->where('id_pengguna', $request->user()->id_pengguna)
            ->first();

        if (! $reservasi) {
            return response()->json(['message' => 'Reservasi tidak ditemukan'], 404);
        }

        // Hanya reservasi dengan status menunggu yang bisa diubah
        if ($reservasi->status !== 'menunggu') {
            return response()->json([
                'message' => 'Reservasi dengan status ' . $reservasi->status . ' tidak dapat diubah',
            ], 422);
        }

        $request->validate([
            'tanggal'       => 'sometimes|date|after_or_equal:today',
            'waktu_mulai'   => 'sometimes|date_format:H:i',
            'waktu_selesai' => 'sometimes|date_format:H:i|after:waktu_mulai',
            'jumlah_orang'  => 'sometimes|integer|min:1|max:50',
            'lokasi_meja'   => 'sometimes|in:indoor,outdoor,private_room',
            'request'       => 'nullable|string|max:500',
        ]);

        $reservasi->update($request->only([
            'tanggal', 'waktu_mulai', 'waktu_selesai',
            'jumlah_orang', 'lokasi_meja', 'request',
        ]));

        return response()->json([
            'message' => 'Reservasi berhasil diperbarui',
            'data'    => $reservasi->load(['meja', 'bundling']),
        ]);
    }

    // DELETE /api/reservasi/{id} — batalkan reservasi
    public function destroy(Request $request, $id)
    {
        $reservasi = Reservasi::where('id_reservasi', $id)
            ->where('id_pengguna', $request->user()->id_pengguna)
            ->first();

        if (! $reservasi) {
            return response()->json(['message' => 'Reservasi tidak ditemukan'], 404);
        }

        if (in_array($reservasi->status, ['selesai', 'dibatalkan'])) {
            return response()->json([
                'message' => 'Reservasi tidak dapat dibatalkan',
            ], 422);
        }

        $reservasi->update(['status' => 'dibatalkan']);

        return response()->json([
            'message' => 'Reservasi berhasil dibatalkan',
        ]);
    }

    // GET /api/meja/tersedia — cek meja yang tersedia
    public function mejaTersedia(Request $request)
    {
        $request->validate([
            'tanggal'       => 'required|date',
            'waktu_mulai'   => 'required|date_format:H:i',
            'waktu_selesai' => 'required|date_format:H:i',
            'jumlah_orang'  => 'required|integer|min:1',
        ]);

        \Illuminate\Support\Facades\Log::info('Checking availability for:', $request->all());

        // ID meja yang sudah dipesan di waktu tersebut
        $mejaTerpesan = Reservasi::where('tanggal', $request->tanggal)
            ->whereNotIn('status', ['dibatalkan', 'no_show'])
            ->where(function ($query) use ($request) {
                $query->whereBetween('waktu_mulai', [$request->waktu_mulai, $request->waktu_selesai])
                      ->orWhereBetween('waktu_selesai', [$request->waktu_mulai, $request->waktu_selesai])
                      ->orWhere(function ($q) use ($request) {
                          $q->where('waktu_mulai', '<=', $request->waktu_mulai)
                            ->where('waktu_selesai', '>=', $request->waktu_selesai);
                      });
            })
            ->pluck('id_meja');

        \Illuminate\Support\Facades\Log::info('Reserved tables IDs:', $mejaTerpesan->toArray());

        // Meja yang tersedia dan kapasitasnya cukup
        // Kita gunakan raw query untuk memastikan kapasitas dibanding sebagai angka
        $mejaTersedia = Meja::whereNotIn('id_meja', $mejaTerpesan)
            ->where('is_active', true)
            ->whereRaw('CAST(kapasitas AS CHAR) >= ?', [$request->jumlah_orang])
            ->get();

        \Illuminate\Support\Facades\Log::info('Available tables count: ' . $mejaTersedia->count());

        return response()->json([
            'message' => 'Meja tersedia',
            'data'    => $mejaTersedia,
        ]);
    }
}