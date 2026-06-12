@extends('layouts.admin')

@section('title', 'Daftar Customer')

@section('content')
<div class="bg-gray-800 rounded-2xl border border-gray-700 overflow-hidden">
    <div class="overflow-x-auto">
        <table class="w-full text-left">
            <thead>
                <tr class="text-gray-400 text-sm uppercase">
                    <th class="px-6 py-4">Nama</th>
                    <th class="px-6 py-4">Email</th>
                    <th class="px-6 py-4">No. Telepon</th>
                    <th class="px-6 py-4">Alamat</th>
                    <th class="px-6 py-4">Terdaftar Pada</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-700">
                @foreach($customers as $cus)
                <tr class="hover:bg-gray-750 transition-colors text-sm">
                    <td class="px-6 py-4 font-medium">{{ $cus->nama }}</td>
                    <td class="px-6 py-4 text-gray-400">{{ $cus->email }}</td>
                    <td class="px-6 py-4">{{ $cus->no_telepon ?? '-' }}</td>
                    <td class="px-6 py-4 text-xs">{{ $cus->alamat ?? '-' }}</td>
                    <td class="px-6 py-4 text-xs text-gray-500">{{ $cus->created_at->format('d M Y') }}</td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
