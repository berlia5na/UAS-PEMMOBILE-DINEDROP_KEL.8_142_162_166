@extends('layouts.admin')

@section('title', 'Daftar Reservasi')

@section('content')
<div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left">
            <thead>
                <tr class="text-gray-400 text-sm uppercase">
                    <th class="px-6 py-4">Kode / Tanggal</th>
                    <th class="px-6 py-4">Customer</th>
                    <th class="px-6 py-4">Meja</th>
                    <th class="px-6 py-4">Status</th>
                    <th class="px-6 py-4">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-700">
                @foreach($reservasis as $res)
                <tr class="hover:bg-gray-750 transition-colors">
                    <td class="px-6 py-4">
                        <p class="font-bold text-rose-500">{{ $res->kode_reservasi }}</p>
                        <p class="text-xs text-gray-400">{{ $res->tanggal }}</p>
                    </td>
                    <td class="px-6 py-4">
                        <p class="font-medium">{{ $res->customer->nama }}</p>
                        <p class="text-xs text-gray-400">{{ $res->customer->email }}</p>
                    </td>
                    <td class="px-6 py-4">
                        <span class="text-sm">Meja {{ $res->meja->nomor_meja }} ({{ $res->meja->lokasi }})</span>
                    </td>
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
                        <span class="px-2 py-1 rounded text-xs border {{ $statusColors[$res->status] }}">
                            {{ ucfirst($res->status) }}
                        </span>
                    </td>
                    <td class="px-6 py-4">
                        <a href="{{ route('admin.reservasi.show', $res->id_reservasi) }}" class="bg-gray-700 hover:bg-gray-600 px-3 py-1 rounded text-xs transition-colors">
                            Detail
                        </a>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
