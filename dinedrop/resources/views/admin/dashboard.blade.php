@extends('layouts.admin')

@section('title', 'Dashboard')

@section('content')
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
    <!-- Stat Cards -->
    <div class="bg-gray-800 p-6 rounded-2xl border border-gray-700">
        <div class="flex items-center justify-between">
            <div>
                <p class="text-sm text-gray-400">Total Meja</p>
                <p class="text-2xl font-bold">{{ $stats['total_meja'] }}</p>
            </div>
            <div class="w-12 h-12 bg-blue-500/20 rounded-xl flex items-center justify-center text-blue-500">
                <i class="fas fa-table text-xl"></i>
            </div>
        </div>
    </div>

    <div class="bg-gray-800 p-6 rounded-2xl border border-gray-700">
        <div class="flex items-center justify-between">
            <div>
                <p class="text-sm text-gray-400">Total Reservasi</p>
                <p class="text-2xl font-bold">{{ $stats['total_reservasi'] }}</p>
            </div>
            <div class="w-12 h-12 bg-rose-500/20 rounded-xl flex items-center justify-center text-rose-500">
                <i class="fas fa-calendar-check text-xl"></i>
            </div>
        </div>
    </div>

    <div class="bg-gray-800 p-6 rounded-2xl border border-gray-700">
        <div class="flex items-center justify-between">
            <div>
                <p class="text-sm text-gray-400">Total Customer</p>
                <p class="text-2xl font-bold">{{ $stats['total_customer'] }}</p>
            </div>
            <div class="w-12 h-12 bg-green-500/20 rounded-xl flex items-center justify-center text-green-500">
                <i class="fas fa-users text-xl"></i>
            </div>
        </div>
    </div>

    <div class="bg-gray-800 p-6 rounded-2xl border border-gray-700">
        <div class="flex items-center justify-between">
            <div>
                <p class="text-sm text-gray-400">Pending Payment</p>
                <p class="text-2xl font-bold">{{ $stats['pending_payment'] }}</p>
            </div>
            <div class="w-12 h-12 bg-amber-500/20 rounded-xl flex items-center justify-center text-amber-500">
                <i class="fas fa-clock text-xl"></i>
            </div>
        </div>
    </div>
</div>

<div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden">
    <div class="p-6 border-b border-gray-700 flex justify-between items-center">
        <h3 class="text-lg font-semibold">Reservasi Terbaru</h3>
        <a href="{{ route('admin.reservasi.index') }}" class="text-rose-500 hover:text-rose-400 text-sm">Lihat Semua</a>
    </div>
    <div class="overflow-x-auto">
        <table class="w-full text-left">
            <thead>
                <tr class="text-gray-400 text-sm uppercase">
                    <th class="px-6 py-4">Customer</th>
                    <th class="px-6 py-4">Meja</th>
                    <th class="px-6 py-4">Tanggal</th>
                    <th class="px-6 py-4">Waktu</th>
                    <th class="px-6 py-4">Status</th>
                    <th class="px-6 py-4">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-700">
                @forelse($recent_reservasi as $res)
                <tr class="hover:bg-gray-750 transition-colors">
                    <td class="px-6 py-4">
                        <div class="flex items-center">
                            <div class="w-8 h-8 rounded-full bg-gray-600 mr-3 flex items-center justify-center">
                                <span class="text-xs">{{ substr($res->customer->nama, 0, 1) }}</span>
                            </div>
                            <div>
                                <p class="font-medium">{{ $res->customer->nama }}</p>
                                <p class="text-xs text-gray-400">{{ $res->kode_reservasi }}</p>
                            </div>
                        </div>
                    </td>
                    <td class="px-6 py-4">Meja {{ $res->meja->nomor_meja }}</td>
                    <td class="px-6 py-4">{{ $res->tanggal }}</td>
                    <td class="px-6 py-4 text-sm">{{ substr($res->waktu_mulai, 0, 5) }} - {{ substr($res->waktu_selesai, 0, 5) }}</td>
                    <td class="px-6 py-4">
                        @php
                            $statusColors = [
                                'menunggu' => 'bg-amber-500/20 text-amber-500 border-amber-500/50',
                                'dikonfirmasi' => 'bg-green-500/20 text-green-500 border-green-500/50',
                                'selesai' => 'bg-blue-500/20 text-blue-500 border-blue-500/50',
                                'dibatalkan' => 'bg-rose-500/20 text-rose-500 border-rose-500/50',
                                'no_show' => 'bg-gray-500/20 text-gray-500 border-gray-500/50',
                            ];
                        @endphp
                        <span class="px-2 py-1 rounded text-xs border {{ $statusColors[$res->status] ?? 'bg-gray-500/20 text-gray-500 border-gray-500/50' }}">
                            {{ ucfirst($res->status) }}
                        </span>
                    </td>
                    <td class="px-6 py-4">
                        <a href="{{ route('admin.reservasi.show', $res->id_reservasi) }}" class="text-gray-400 hover:text-white">
                            <i class="fas fa-eye"></i>
                        </a>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="6" class="px-6 py-10 text-center text-gray-500">Belum ada data reservasi.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
