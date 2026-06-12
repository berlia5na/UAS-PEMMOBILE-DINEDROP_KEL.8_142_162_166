<?php

namespace App\Http\Controllers\AdminWeb;

use App\Http\Controllers\Controller;
use App\Models\Bundling;
use Illuminate\Http\Request;

class BundlingController extends Controller
{
    public function index()
    {
        $bundlings = Bundling::all();
        return view('admin.bundling.index', compact('bundlings'));
    }

    public function create()
    {
        return view('admin.bundling.create');
    }

    public function store(Request $request)
    {
        $request->validate([
            'nama_paket' => 'required|string|max:100',
            'deskripsi' => 'nullable|string',
            'harga_asli' => 'required|numeric|min:0',
            'harga_diskon' => 'required|numeric|min:0',
            'item_list' => 'required|array',
            'status' => 'required|boolean',
        ]);

        Bundling::create($request->all());

        return redirect()->route('admin.bundling.index')->with('success', 'Paket bundling berhasil ditambahkan.');
    }

    public function edit(Bundling $bundling)
    {
        return view('admin.bundling.edit', compact('bundling'));
    }

    public function update(Request $request, Bundling $bundling)
    {
        $request->validate([
            'nama_paket' => 'required|string|max:100',
            'deskripsi' => 'nullable|string',
            'harga_asli' => 'required|numeric|min:0',
            'harga_diskon' => 'required|numeric|min:0',
            'item_list' => 'required|array',
            'status' => 'required|boolean',
        ]);

        $bundling->update($request->all());

        return redirect()->route('admin.bundling.index')->with('success', 'Paket bundling berhasil diperbarui.');
    }

    public function destroy(Bundling $bundling)
    {
        $bundling->delete();
        return redirect()->route('admin.bundling.index')->with('success', 'Paket bundling berhasil dihapus.');
    }
}
