<?php

namespace App\Http\Controllers\AdminWeb;

use App\Http\Controllers\Controller;
use App\Models\Meja;
use Illuminate\Http\Request;

class MejaController extends Controller
{
    public function index()
    {
        $mejas = Meja::orderBy('nomor_meja')->get();
        return view('admin.meja.index', compact('mejas'));
    }

    public function create()
    {
        return view('admin.meja.create');
    }

    public function store(Request $request)
    {
        $request->validate([
            'nomor_meja' => 'required|unique:meja,nomor_meja',
            'kapasitas' => 'required|integer|min:1',
            'lokasi' => 'required|in:indoor,outdoor,private_room',
            'status' => 'required|in:available,occupied,booked',
        ]);

        Meja::create($request->all());

        return redirect()->route('admin.meja.index')->with('success', 'Meja berhasil ditambahkan.');
    }

    public function edit(Meja $meja)
    {
        return view('admin.meja.edit', compact('meja'));
    }

    public function update(Request $request, Meja $meja)
    {
        $request->validate([
            'nomor_meja' => 'required|unique:meja,nomor_meja,' . $meja->id_meja . ',id_meja',
            'kapasitas' => 'required|integer|min:1',
            'lokasi' => 'required|in:indoor,outdoor,private_room',
            'status' => 'required|in:available,occupied,booked',
        ]);

        $meja->update($request->all());

        return redirect()->route('admin.meja.index')->with('success', 'Meja berhasil diperbarui.');
    }

    public function destroy(Meja $meja)
    {
        $meja->delete();
        return redirect()->route('admin.meja.index')->with('success', 'Meja berhasil dihapus.');
    }
}
