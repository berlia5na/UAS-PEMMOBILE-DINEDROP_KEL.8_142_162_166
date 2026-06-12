@extends('layouts.admin')

@section('title', isset($bundling) ? 'Edit Paket' : 'Tambah Paket')

@section('content')
<div class="max-w-3xl bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden" x-data="{ items: {{ json_encode($bundling->item_list ?? []) }} }">
    <div class="p-6 border-b border-gray-700">
        <h3 class="text-lg font-semibold">{{ isset($bundling) ? 'Perbarui Paket Bundling' : 'Masukkan Paket Bundling Baru' }}</h3>
    </div>
    <form action="{{ isset($bundling) ? route('admin.bundling.update', $bundling->id_bundle) : route('admin.bundling.store') }}" method="POST" class="p-6 space-y-4">
        @csrf
        @if(isset($bundling)) @method('PUT') @endif

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1">Nama Paket</label>
                <input type="text" name="nama_paket" value="{{ old('nama_paket', $bundling->nama_paket ?? '') }}" 
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                @error('nama_paket') <p class="text-rose-500 text-xs mt-1">{{ $message }}</p> @enderror
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1">Status</label>
                <select name="status" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                    <option value="1" {{ old('status', $bundling->status ?? '1') == '1' ? 'selected' : '' }}>Aktif</option>
                    <option value="0" {{ old('status', $bundling->status ?? '1') == '0' ? 'selected' : '' }}>Non-aktif</option>
                </select>
            </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
            <div>
                <label class="block text-sm text-gray-400 mb-1">Harga Asli</label>
                <input type="number" name="harga_asli" value="{{ old('harga_asli', $bundling->harga_asli ?? '') }}" 
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
            </div>
            <div>
                <label class="block text-sm text-gray-400 mb-1">Harga Diskon</label>
                <input type="number" name="harga_diskon" value="{{ old('harga_diskon', $bundling->harga_diskon ?? '') }}" 
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
            </div>
        </div>

        <div>
            <label class="block text-sm text-gray-400 mb-1">Deskripsi</label>
            <textarea name="deskripsi" rows="3" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">{{ old('deskripsi', $bundling->deskripsi ?? '') }}</textarea>
        </div>

        <!-- Item List -->
        <div>
            <label class="block text-sm text-gray-400 mb-2">Daftar Item</label>
            <div class="space-y-2">
                <template x-for="(item, index) in items" :key="index">
                    <div class="flex items-center space-x-2">
                        <input type="text" :name="'item_list[]'" x-model="items[index]" 
                               class="flex-1 bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white text-sm">
                        <button type="button" @click="items.splice(index, 1)" class="text-rose-500 hover:text-rose-400">
                            <i class="fas fa-minus-circle"></i>
                        </button>
                    </div>
                </template>
                <button type="button" @click="items.push('')" class="text-blue-400 hover:text-blue-300 text-sm flex items-center mt-2">
                    <i class="fas fa-plus-circle mr-2"></i> Tambah Item
                </button>
            </div>
            @error('item_list') <p class="text-rose-500 text-xs mt-1">{{ $message }}</p> @enderror
        </div>

        <div class="pt-4 flex space-x-3">
            <button type="submit" class="flex-1 bg-rose-600 hover:bg-rose-700 text-white font-bold py-2 rounded-xl transition-colors">
                {{ isset($bundling) ? 'Simpan Perubahan' : 'Tambah Paket' }}
            </button>
            <a href="{{ route('admin.bundling.index') }}" class="flex-1 bg-gray-700 hover:bg-gray-600 text-center py-2 rounded-xl transition-colors">
                Batal
            </a>
        </div>
    </form>
</div>
@endsection
