@extends('layouts.admin')

@section('title', 'Kelola Meja')

@section('content')
<div class="mb-6 flex justify-between items-center">
    <p class="text-gray-400">Total: {{ $mejas->count() }} Meja</p>
    <a href="{{ route('admin.meja.create') }}" class="bg-rose-600 hover:bg-rose-700 text-white px-4 py-2 rounded-xl transition-colors flex items-center">
        <i class="fas fa-plus mr-2"></i> Tambah Meja
    </a>
</div>

<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
    @foreach($mejas as $meja)
    <div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden hover:border-rose-500/50 transition-colors group">
        <div class="p-6">
            <div class="flex justify-between items-start mb-4">
                <div class="w-12 h-12 bg-gray-700 rounded-xl flex items-center justify-center text-rose-500">
                    <i class="fas fa-table text-xl"></i>
                </div>
                @php
                    $statusColors = [
                        'available' => 'bg-green-500/20 text-green-500 border-green-500/50',
                        'occupied' => 'bg-rose-500/20 text-rose-500 border-rose-500/50',
                        'booked' => 'bg-amber-500/20 text-amber-500 border-amber-500/50',
                    ];
                @endphp
                <span class="px-2 py-1 rounded text-[10px] uppercase font-bold border {{ $statusColors[$meja->status] }}">
                    {{ $meja->status }}
                </span>
            </div>
            
            <h3 class="text-lg font-bold mb-1">Meja {{ $meja->nomor_meja }}</h3>
            <p class="text-sm text-gray-400 mb-4">{{ ucfirst($meja->lokasi) }} • Kapasitas: {{ $meja->kapasitas }} Orang</p>
            
            <div class="flex items-center space-x-2 pt-4 border-t border-gray-700">
                <a href="{{ route('admin.meja.edit', $meja->id_meja) }}" class="flex-1 bg-gray-700 hover:bg-gray-600 text-center py-2 rounded-lg text-sm transition-colors">
                    <i class="fas fa-edit mr-1 text-blue-400"></i> Edit
                </a>
                <form action="{{ route('admin.meja.destroy', $meja->id_meja) }}" method="POST" class="flex-1" onsubmit="return confirm('Hapus meja ini?')">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="w-full bg-gray-700 hover:bg-rose-500/20 hover:text-rose-500 text-center py-2 rounded-lg text-sm transition-colors group-hover:bg-gray-600">
                        <i class="fas fa-trash-alt mr-1"></i> Hapus
                    </button>
                </form>
            </div>
        </div>
    </div>
    @endforeach
</div>
@endsection
