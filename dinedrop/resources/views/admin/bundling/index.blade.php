@extends('layouts.admin')

@section('title', 'Paket Bundling')

@section('content')
<div class="mb-6 flex justify-between items-center">
    <p class="text-gray-400">Total: {{ $bundlings->count() }} Paket</p>
    <a href="{{ route('admin.bundling.create') }}" class="bg-rose-600 hover:bg-rose-700 text-white px-4 py-2 rounded-xl transition-colors flex items-center">
        <i class="fas fa-plus mr-2"></i> Tambah Paket
    </a>
</div>

<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
    @foreach($bundlings as $bundling)
    <div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden hover:border-amber-500/50 transition-colors">
        <div class="p-6">
            <div class="flex justify-between items-start mb-4">
                <div class="w-12 h-12 bg-amber-500/20 rounded-xl flex items-center justify-center text-amber-500">
                    <i class="fas fa-box-open text-xl"></i>
                </div>
                <span class="px-2 py-1 rounded text-[10px] uppercase font-bold border {{ $bundling->status ? 'bg-green-500/20 text-green-500 border-green-500/50' : 'bg-gray-500/20 text-gray-500 border-gray-500/50' }}">
                    {{ $bundling->status ? 'Aktif' : 'Non-aktif' }}
                </span>
            </div>
            
            <h3 class="text-lg font-bold mb-1">{{ $bundling->nama_paket }}</h3>
            <p class="text-2xl font-bold text-rose-500 mb-2">Rp {{ number_format($bundling->harga_diskon, 0, ',', '.') }}</p>
            <p class="text-xs text-gray-500 line-through mb-4">Rp {{ number_format($bundling->harga_asli, 0, ',', '.') }}</p>
            
            <div class="space-y-1 mb-6">
                @foreach($bundling->item_list as $item)
                <div class="flex items-center text-xs text-gray-400">
                    <i class="fas fa-check text-green-500 mr-2"></i>
                    {{ $item }}
                </div>
                @endforeach
            </div>
            
            <div class="flex items-center space-x-2 pt-4 border-t border-gray-700">
                <a href="{{ route('admin.bundling.edit', $bundling->id_bundle) }}" class="flex-1 bg-gray-700 hover:bg-gray-600 text-center py-2 rounded-lg text-sm transition-colors">
                    <i class="fas fa-edit mr-1 text-blue-400"></i> Edit
                </a>
                <form action="{{ route('admin.bundling.destroy', $bundling->id_bundle) }}" method="POST" class="flex-1" onsubmit="return confirm('Hapus paket ini?')">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="w-full bg-gray-700 hover:bg-rose-500/20 hover:text-rose-500 text-center py-2 rounded-lg text-sm transition-colors">
                        <i class="fas fa-trash-alt mr-1"></i> Hapus
                    </button>
                </form>
            </div>
        </div>
    </div>
    @endforeach
</div>
@endsection
