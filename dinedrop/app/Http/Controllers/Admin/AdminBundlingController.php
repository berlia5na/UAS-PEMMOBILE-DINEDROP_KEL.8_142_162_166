<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\BundlingPackage;
use Illuminate\Http\Request;

class AdminBundlingController extends Controller
{
    // GET /api/admin/bundling
    public function index()
    {
        $bundling = BundlingPackage::withTrashed()->orderByDesc('created_at')->get();

        return response()->json([
            'message' => 'Data bundling berhasil diambil',
            'data'    => $bundling,
        ]);
    }

    // POST /api/admin/bundling
    public function store(Request $request)
    {
        $request->validate([
            'nama_paket'        => 'required|string|max:100',
            'deskripsi'         => 'nullable|string',
            'harga_normal'      => 'required|numeric|min:0',
            'harga_diskon'      => 'required|numeric|min:0',
            'persentase_diskon' => 'nullable|numeric|min:0|max:100',
            'min_orang'         => 'required|integer|min:1',
            'max_orang'         => 'nullable|integer|min:1',
            'stok'              => 'required|integer|min:0',
            'berlaku_mulai'     => 'nullable|date',
            'berlaku_sampai'    => 'nullable|date|after_or_equal:berlaku_mulai',
        ]);

        $bundling = BundlingPackage::create($request->only([
            'nama_paket', 'deskripsi', 'harga_normal', 'harga_diskon',
            'persentase_diskon', 'min_orang', 'max_orang', 'stok',
            'berlaku_mulai', 'berlaku_sampai',
        ]));

        return response()->json([
            'message' => 'Paket bundling berhasil ditambahkan',
            'data'    => $bundling,
        ], 201);
    }

    // PUT /api/admin/bundling/{id}
    public function update(Request $request, $id)
    {
        $bundling = BundlingPackage::findOrFail($id);

        $request->validate([
            'nama_paket'        => 'sometimes|string|max:100',
            'deskripsi'         => 'nullable|string',
            'harga_normal'      => 'sometimes|numeric|min:0',
            'harga_diskon'      => 'sometimes|numeric|min:0',
            'persentase_diskon' => 'nullable|numeric|min:0|max:100',
            'min_orang'         => 'sometimes|integer|min:1',
            'max_orang'         => 'nullable|integer|min:1',
            'stok'              => 'sometimes|integer|min:0',
            'is_active'         => 'sometimes|boolean',
            'berlaku_mulai'     => 'nullable|date',
            'berlaku_sampai'    => 'nullable|date|after_or_equal:berlaku_mulai',
        ]);

        $bundling->update($request->only([
            'nama_paket', 'deskripsi', 'harga_normal', 'harga_diskon',
            'persentase_diskon', 'min_orang', 'max_orang', 'stok',
            'is_active', 'berlaku_mulai', 'berlaku_sampai',
        ]));

        return response()->json([
            'message' => 'Paket bundling berhasil diperbarui',
            'data'    => $bundling,
        ]);
    }

    // DELETE /api/admin/bundling/{id}
    public function destroy($id)
    {
        $bundling = BundlingPackage::findOrFail($id);
        $bundling->delete();

        return response()->json([
            'message' => 'Paket bundling berhasil dihapus',
        ]);
    }
}