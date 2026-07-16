@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow">
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-bold">Manajemen Hotel</h1>
        <a href="{{ route('admin.hotels.create') }}" class="bg-blue-600 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded transition">
            + Tambah Hotel Baru
        </a>
    </div>

    <div class="overflow-x-auto">
        <table class="min-w-full bg-white border border-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Gambar</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Nama & Lokasi</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Rating</th>
                    <th class="py-3 px-4 border-b text-right text-xs font-semibold text-gray-600 uppercase">Harga</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                @forelse($hotels as $hotel)
                    <tr class="hover:bg-gray-50">
                        <td class="py-3 px-4 w-24">
                            @if(Str::startsWith($hotel->image_url, 'assets/'))
                                <span class="text-xs text-gray-500 italic">Default Asset</span>
                            @else
                                <img src="{{ asset($hotel->image_url) }}" alt="hotel" class="h-16 w-16 object-cover rounded shadow-sm">
                            @endif
                        </td>
                        <td class="py-3 px-4">
                            <div class="text-sm font-bold text-gray-900">{{ $hotel->name }}</div>
                            <div class="text-xs text-gray-500">{{ $hotel->location }}</div>
                            <div class="text-xs text-gray-400 mt-1">ID: {{ $hotel->id }}</div>
                        </td>
                        <td class="py-3 px-4 text-center text-sm font-bold text-yellow-600">
                            ★ {{ $hotel->rating }}
                        </td>
                        <td class="py-3 px-4 text-right text-sm font-medium text-green-700">
                            Rp {{ number_format($hotel->price, 0, ',', '.') }}
                        </td>
                        <td class="py-3 px-4 text-center">
                            <div class="flex justify-center space-x-2">
                                <a href="{{ route('admin.hotels.edit', $hotel->id) }}" class="bg-yellow-500 hover:bg-yellow-600 text-white font-bold py-1 px-3 rounded text-xs">
                                    Edit
                                </a>
                                <form action="{{ route('admin.hotels.destroy', $hotel->id) }}" method="POST" onsubmit="return confirm('Apakah Anda yakin ingin menghapus hotel ini? Tindakan ini tidak dapat dibatalkan.');">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="bg-red-500 hover:bg-red-600 text-white font-bold py-1 px-3 rounded text-xs">
                                        Hapus
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="5" class="py-6 px-4 text-center text-gray-500">
                            Belum ada hotel yang terdaftar.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
