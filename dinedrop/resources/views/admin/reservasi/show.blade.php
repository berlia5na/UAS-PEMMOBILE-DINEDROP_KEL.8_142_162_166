@extends('layouts.admin')

@section('title', 'Detail Reservasi ' . $reservasi->kode_reservasi)

@section('content')
<div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
    <div class="lg:col-span-2 space-y-6">
        <!-- Main Info -->
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2">Informasi Reservasi</h3>
            <div class="grid grid-cols-2 gap-6">
                <div>
                    <p class="text-sm text-gray-400">Customer</p>
                    <p class="font-bold">{{ $reservasi->customer->nama }}</p>
                </div>
                <div>
                    <p class="text-sm text-gray-400">Meja</p>
                    <p class="font-bold">Meja {{ $reservasi->meja->nomor_meja }} ({{ ucfirst($reservasi->meja->lokasi) }})</p>
                </div>
                <div>
                    <p class="text-sm text-gray-400">Tanggal</p>
                    <p class="font-bold">{{ $reservasi->tanggal }}</p>
                </div>
                <div>
                    <p class="text-sm text-gray-400">Waktu</p>
                    <p class="font-bold">{{ substr($reservasi->waktu_mulai, 0, 5) }} - {{ substr($reservasi->waktu_selesai, 0, 5) }}</p>
                </div>
                <div>
                    <p class="text-sm text-gray-400">Jumlah Orang</p>
                    <p class="font-bold">{{ $reservasi->jumlah_orang }} Orang</p>
                </div>
                <div>
                    <p class="text-sm text-gray-400">Paket Bundling</p>
                    <p class="font-bold">{{ $reservasi->bundling->nama_paket ?? 'Tidak menggunakan paket' }}</p>
                </div>
            </div>
            
            @if($reservasi->request)
            <div class="mt-6 p-4 bg-gray-900 rounded-xl border border-gray-700">
                <p class="text-sm text-gray-400 mb-1">Permintaan Khusus:</p>
                <p class="italic">"{{ $reservasi->request }}"</p>
            </div>
            @endif
        </div>

        <!-- Payment Info -->
        @if($reservasi->payment)
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2 flex justify-between items-center">
                <span>Informasi Pembayaran</span>
                <a href="{{ route('admin.payment.show', $reservasi->payment->id_payment) }}" class="text-blue-400 text-xs hover:underline">Detail Pembayaran</a>
            </h3>
            <div class="grid grid-cols-2 gap-4 text-sm">
                <div class="flex justify-between">
                    <span class="text-gray-400">Total Tagihan:</span>
                    <span class="font-bold">Rp {{ number_format($reservasi->payment->total_tagihan, 0, ',', '.') }}</span>
                </div>
                <div class="flex justify-between">
                    <span class="text-gray-400">Status Bayar:</span>
                    <span class="font-bold uppercase text-amber-500">{{ $reservasi->payment->status_pembayaran }}</span>
                </div>
            </div>
        </div>
        @endif
    </div>

    <!-- Sidebar Info / Update Status -->
    <div class="space-y-6">
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2">Update Status</h3>
            <form action="{{ route('admin.reservasi.update', $reservasi->id_reservasi) }}" method="POST" class="space-y-4">
                @csrf
                @method('PUT')
                
                <div>
                    <label class="block text-sm text-gray-400 mb-1">Status Reservasi</label>
                    <select name="status" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white text-sm">
                        @foreach(['menunggu', 'dikonfirmasi', 'selesai', 'dibatalkan', 'no_show'] as $st)
                        <option value="{{ $st }}" {{ $reservasi->status == $st ? 'selected' : '' }}>{{ ucfirst($st) }}</option>
                        @endforeach
                    </select>
                </div>

                <div>
                    <label class="block text-sm text-gray-400 mb-1">Catatan Admin</label>
                    <textarea name="catatan_admin" rows="3" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white text-sm" placeholder="Catatan internal...">{{ $reservasi->catatan_admin }}</textarea>
                </div>

                <button type="submit" class="w-full bg-rose-600 hover:bg-rose-700 text-white font-bold py-2 rounded-xl transition-colors">
                    Simpan Perubahan
                </button>
            </form>
        </div>

        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6 text-center">
            <p class="text-gray-400 text-xs mb-4">Waktu Reservasi Dibuat:</p>
            <p class="text-sm font-medium">{{ $reservasi->created_at->format('d M Y, H:i') }}</p>
        </div>
    </div>
</div>
@endsection
