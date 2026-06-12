@extends('layouts.admin')

@section('title', 'Daftar Pembayaran')

@section('content')
<div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left">
            <thead>
                <tr class="text-gray-400 text-sm uppercase">
                    <th class="px-6 py-4">Kode Pembayaran</th>
                    <th class="px-6 py-4">Customer</th>
                    <th class="px-6 py-4">Total</th>
                    <th class="px-6 py-4">Status</th>
                    <th class="px-6 py-4">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-700">
                @foreach($payments as $pay)
                <tr class="hover:bg-gray-750 transition-colors">
                    <td class="px-6 py-4">
                        <p class="font-bold text-amber-500">{{ $pay->kode_pembayaran }}</p>
                        <p class="text-[10px] text-gray-500">{{ $pay->created_at->format('d/m/Y H:i') }}</p>
                    </td>
                    <td class="px-6 py-4">
                        <p class="text-sm">{{ $pay->reservasi->customer->nama }}</p>
                    </td>
                    <td class="px-6 py-4">
                        <p class="font-bold">Rp {{ number_format($pay->total_tagihan, 0, ',', '.') }}</p>
                        <p class="text-[10px] text-gray-500">Metode: {{ strtoupper($pay->metode_pembayaran) }}</p>
                    </td>
                    <td class="px-6 py-4">
                        @php
                            $stColors = [
                                'menunggu' => 'bg-amber-500/20 text-amber-500 border-amber-500/50',
                                'dp_dibayar' => 'bg-blue-500/20 text-blue-500 border-blue-500/50',
                                'lunas' => 'bg-green-500/20 text-green-500 border-green-500/50',
                                'dibatalkan' => 'bg-rose-500/20 text-rose-500 border-rose-500/50',
                            ];
                        @endphp
                        <span class="px-2 py-1 rounded text-[10px] border {{ $stColors[$pay->status_pembayaran] ?? 'bg-gray-500/20 text-gray-500 border-gray-500/50' }}">
                            {{ strtoupper($pay->status_pembayaran) }}
                        </span>
                    </td>
                    <td class="px-6 py-4">
                        <a href="{{ route('admin.payment.show', $pay->id_payment) }}" class="text-gray-400 hover:text-white">
                            <i class="fas fa-search-dollar"></i>
                        </a>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
