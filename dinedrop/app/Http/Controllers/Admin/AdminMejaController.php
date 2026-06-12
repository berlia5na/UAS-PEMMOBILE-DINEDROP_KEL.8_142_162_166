<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Meja;
use Illuminate\Http\Request;

class AdminMejaController extends Controller
{
    // GET /api/admin/meja
    public function index()
    {
        $meja = Meja::orderBy('nomor_meja')->get();

        return response()->json([
            'message' => 'Data meja berhasil diambil',
            'data'    => $meja,
        ]);
    }

    // POST /api/admin/meja
    public function store(Request $request)
    {
        $request->validate([
            'nomor_meja' => 'required|integer|unique:meja,nomor_meja',
            'nama_meja'  => 'nullable|string|max:50',
            'kapasitas'  => 'required|in:2,4,6,8,10',
            'lokasi'     => 'required|in:indoor,outdoor,private_room',
            'deskripsi'  => 'nullable|string',
        ]);

        $meja = Meja::create($request->only([
            'nomor_meja', 'nama_meja', 'kapasitas',
            'lokasi', 'deskripsi',
        ]));

        return response()->json([
            'message' => 'Meja berhasil ditambahkan',
            'data'    => $meja,
        ], 201);
    }

    // PUT /api/admin/meja/{id}
    public function update(Request $request, $id)
    {
        $meja = Meja::findOrFail($id);

        $request->validate([
            'nomor_meja' => 'sometimes|integer|unique:meja,nomor_meja,' . $id . ',id_meja',
            'nama_meja'  => 'nullable|string|max:50',
            'kapasitas'  => 'sometimes|in:2,4,6,8,10',
            'lokasi'     => 'sometimes|in:indoor,outdoor,private_room',
            'status'     => 'sometimes|in:available,occupied,reserved,maintenance',
            'is_active'  => 'sometimes|boolean',
            'deskripsi'  => 'nullable|string',
        ]);

        $meja->update($request->only([
            'nomor_meja', 'nama_meja', 'kapasitas',
            'lokasi', 'status', 'is_active', 'deskripsi',
        ]));

        return response()->json([
            'message' => 'Meja berhasil diperbarui',
            'data'    => $meja,
        ]);
    }

    // DELETE /api/admin/meja/{id}
    public function destroy($id)
    {
        $meja = Meja::findOrFail($id);
        $meja->delete();

        return response()->json([
            'message' => 'Meja berhasil dihapus',
        ]);
    }
}