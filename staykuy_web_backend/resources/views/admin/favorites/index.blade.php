@extends('admin.layout')

@section('content')
<div class="grid grid-cols-1 md:grid-cols-2 gap-6">
    
    <!-- Statistik Hotel Terfavorit -->
    <div>
        <div class="bg-white p-6 rounded shadow sticky top-6">
            <h1 class="text-2xl font-bold mb-6">Peringkat Hotel Terfavorit</h1>
            <div class="overflow-x-auto">
                <table class="min-w-full bg-white border border-gray-200">
                    <thead class="bg-gray-50">
                        <tr>
                            <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Peringkat</th>
                            <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Hotel</th>
                            <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Jumlah Disukai</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-200">
                        @forelse($favoriteStats as $index => $stat)
                            <tr class="hover:bg-gray-50">
                                <td class="py-3 px-4 text-center font-bold text-gray-500">
                                    #{{ $index + 1 }}
                                </td>
                                <td class="py-3 px-4">
                                    <div class="text-sm font-bold text-gray-900">{{ $stat->hotel ? $stat->hotel->name : 'N/A' }}</div>
                                    <div class="text-xs text-gray-500">ID: {{ $stat->hotel_id }}</div>
                                </td>
                                <td class="py-3 px-4 text-center">
                                    <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-bold bg-pink-100 text-pink-700">
                                        ❤️ {{ $stat->total_favorites }}
                                    </span>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="3" class="py-6 px-4 text-center text-gray-500">
                                    Belum ada data favorit.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Aktivitas Terbaru -->
    <div>
        <div class="bg-white p-6 rounded shadow">
            <h2 class="text-xl font-bold mb-4 border-b pb-2">Aktivitas Terbaru</h2>
            <ul class="space-y-4">
                @forelse($recentFavorites as $fav)
                    <li class="flex items-start space-x-3 p-3 bg-gray-50 rounded border border-gray-100">
                        <div class="text-pink-500 mt-1">❤️</div>
                        <div>
                            <p class="text-sm text-gray-800">
                                <span class="font-bold">{{ $fav->user ? $fav->user->name : 'N/A' }}</span> menyukai 
                                <span class="font-bold">{{ $fav->hotel ? $fav->hotel->name : 'N/A' }}</span>
                            </p>
                            <p class="text-xs text-gray-500">{{ $fav->created_at->diffForHumans() }} ({{ $fav->created_at->format('d M Y, H:i') }})</p>
                        </div>
                    </li>
                @empty
                    <li class="text-gray-500 text-sm text-center py-4">Belum ada aktivitas.</li>
                @endforelse
            </ul>
        </div>
    </div>

</div>
@endsection
