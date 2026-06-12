@extends('layouts.admin')

@section('title', 'Detail Pembayaran ' . $pay->kode_pembayaran)

@section('content')
@php $pay = $payment; @endphp
<div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
    <div class="space-y-6">
        <!-- Details -->
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2">Rincian Tagihan</h3>
            <div class="space-y-4">
                <div class="flex justify-between items-center">
                    <span class="text-gray-400">Total Tagihan:</span>
                    <span class="text-xl font-bold">Rp {{ number_format($pay->total_tagihan, 0, ',', '.') }}</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-gray-400">Jumlah DP:</span>
                    <span class="text-lg font-semibold text-rose-400">Rp {{ number_format($pay->jumlah_dp, 0, ',', '.') }}</span>
                </div>
                <div class="flex justify-between items-center pt-2 border-t border-gray-700">
                    <span class="text-gray-400">Sisa Tagihan:</span>
                    <span class="text-lg font-semibold">Rp {{ number_format($pay->sisa_tagihan, 0, ',', '.') }}</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-gray-400">Metode:</span>
                    <span class="font-bold">{{ strtoupper($pay->metode_pembayaran) }}</span>
                </div>
            </div>
        </div>

        <!-- Proof of Payment -->
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2">Bukti Pembayaran</h3>
            @if($pay->bukti_pembayaran)
                <div class="rounded-xl overflow-hidden border border-gray-700 bg-gray-900">
                    <img src="{{ asset('storage/' . $pay->bukti_pembayaran) }}" alt="Bukti Pembayaran" class="w-full h-auto">
                </div>
                <div class="mt-4 flex justify-center">
                    <a href="{{ asset('storage/' . $pay->bukti_pembayaran) }}" target="_blank" class="text-blue-400 text-sm hover:underline">Lihat Gambar Penuh</a>
                </div>
            @else
                <div class="py-12 text-center border-2 border-dashed border-gray-700 rounded-xl">
                    <i class="fas fa-image text-gray-600 text-4xl mb-2"></i>
                    <p class="text-gray-500">Belum ada bukti pembayaran yang diupload.</p>
                </div>
            @endif
        </div>
    </div>

    <div class="space-y-6">
        <!-- Update Status -->
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-lg font-semibold mb-4 border-b border-gray-700 pb-2">Konfirmasi Pembayaran</h3>
            <form action="{{ route('admin.payment.update', $pay->id_payment) }}" method="POST" class="space-y-4">
                @csrf
                @method('PUT')
                
                <div>
                    <label class="block text-sm text-gray-400 mb-1">Status Pembayaran</label>
                    <select name="status_pembayaran" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white">
                        <option value="menunggu" {{ $pay->status_pembayaran == 'menunggu' ? 'selected' : '' }}>MENUNGGU</option>
                        <option value="dp_dibayar" {{ $pay->status_pembayaran == 'dp_dibayar' ? 'selected' : '' }}>DP DIBAYAR</option>
                        <option value="lunas" {{ $pay->status_pembayaran == 'lunas' ? 'selected' : '' }}>LUNAS</option>
                        <option value="dibatalkan" {{ $pay->status_pembayaran == 'dibatalkan' ? 'selected' : '' }}>DIBATALKAN</option>
                        <option value="kadaluarsa" {{ $pay->status_pembayaran == 'kadaluarsa' ? 'selected' : '' }}>KADALUARSA</option>
                    </select>
                </div>

                <div>
                    <label class="block text-sm text-gray-400 mb-1">Catatan</label>
                    <textarea name="catatan" rows="3" class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-2 focus:border-rose-500 focus:outline-none text-white text-sm" placeholder="Kirim pesan ke customer...">{{ $pay->catatan }}</textarea>
                </div>

                <button type="submit" class="w-full bg-amber-600 hover:bg-amber-700 text-white font-bold py-2 rounded-xl transition-colors">
                    Perbarui Status Pembayaran
                </button>
            </form>
            <p class="mt-4 text-[10px] text-gray-500 italic">Catatan: Mengubah status ke DP DIBAYAR atau LUNAS akan otomatis mengonfirmasi reservasi terkait.</p>
        </div>

        <!-- Reservasi Brief -->
        <div class="bg-gray-800 rounded-2xl border border-gray-700 p-6">
            <h3 class="text-sm font-semibold text-gray-400 mb-3 uppercase tracking-wider">Reservasi Terkait</h3>
            <div class="space-y-2">
                <div class="flex justify-between">
                    <span class="text-gray-400 text-xs">Customer:</span>
                    <span class="text-xs">{{ $pay->reservasi->customer->nama }}</span>
                </div>
                <div class="flex justify-between">
                    <span class="text-gray-400 text-xs">Meja:</span>
                    <span class="text-xs">Meja {{ $pay->reservasi->meja->nomor_meja }}</span>
                </div>
                <div class="flex justify-between">
                    <span class="text-gray-400 text-xs">Tanggal:</span>
                    <span class="text-xs">{{ $pay->reservasi->tanggal }}</span>
                </div>
            </div>
            <a href="{{ route('admin.reservasi.show', $pay->reservasi->id_reservasi) }}" class="block mt-4 text-center text-xs text-rose-400 hover:text-rose-300">
                Lihat Reservasi Lengkap →
            </a>
        </div>
    </div>
</div>
@endsection
