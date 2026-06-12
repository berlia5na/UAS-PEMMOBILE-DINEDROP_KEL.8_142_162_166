@extends('layouts.admin')

@section('title', isset($meja) ? 'Edit Meja' : 'Tambah Meja')

@section('content')
<div class="max-w-2xl bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden">
    <div class="p-6 border-b border-gray-700">
        <h3 class="text-lg font-semibold">{{ isset($meja) ? 'Perbarui Data Meja' : 'Masukkan Data Meja Baru' }}</h3>
    </div>
    <form action="{{ isset($meja) ? route('admin.meja.update', $meja->id_meja) : route('admin.meja.store') }}" method="POST" class="p-6 space-y-4">
        @csrf
        @if(isset($meja)) @method('PUT') @endif

        <div class="grid grid-cols-2 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1">Nomor Meja</label>
                <input type="text" name="nomor_meja" value="{{ old('nomor_meja', $meja->nomor_meja ?? '') }}" 
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                @error('nomor_meja') <p class="text-rose-500 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1">Kapasitas (Orang)</label>
                <input type="number" name="kapasitas" value="{{ old('kapasitas', $meja->kapasitas ?? '2') }}" 
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                @error('kapasitas') <p class="text-rose-500 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
        </div>

        <div>
            <label class="block text-sm text-gray-400 mb-1">Lokasi</label>
            <select name="lokasi" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                <option value="indoor" {{ old('lokasi', $meja->lokasi ?? '') == 'indoor' ? 'selected' : '' }}>Indoor</option>
                <option value="outdoor" {{ old('lokasi', $meja->lokasi ?? '') == 'outdoor' ? 'selected' : '' }}>Outdoor</option>
                <option value="private_room" {{ old('lokasi', $meja->lokasi ?? '') == 'private_room' ? 'selected' : '' }}>Private Room</option>
            </select>
        </div>

        <div>
            <label class="block text-sm text-gray-400 mb-1">Status</label>
            <select name="status" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                <option value="available" {{ old('status', $meja->status ?? '') == 'available' ? 'selected' : '' }}>Available</option>
                <option value="occupied" {{ old('status', $meja->status ?? '') == 'occupied' ? 'selected' : '' }}>Occupied</option>
                <option value="booked" {{ old('status', $meja->status ?? '') == 'booked' ? 'selected' : '' }}>Booked</option>
            </select>
        </div>

        <div class="pt-4 flex space-x-3">
            <button type="submit" class="flex-1 bg-rose-600 hover:bg-rose-700 text-white font-bold py-2 rounded-xl transition-colors">
                {{ isset($meja) ? 'Simpan Perubahan' : 'Tambah Meja' }}
            </button>
            <a href="{{ route('admin.meja.index') }}" class="flex-1 bg-gray-700 hover:bg-gray-600 text-center py-2 rounded-xl transition-colors">
                Batal
            </a>
        </div>
    </form>
</div>
@endsection
