@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow">
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-bold">Moderasi Ulasan (Reviews)</h1>
    </div>

    <div class="overflow-x-auto">
        <table class="min-w-full bg-white border border-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Pelanggan</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Hotel</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Rating</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase w-1/3">Ulasan</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                @forelse($reviews as $review)
                    <tr class="hover:bg-gray-50">
                        <td class="py-3 px-4">
                            <div class="text-sm font-bold text-gray-900">{{ $review->user ? $review->user->name : 'N/A' }}</div>
                            <div class="text-xs text-gray-500">{{ $review->created_at->format('d M Y H:i') }}</div>
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-700">
                            {{ $review->hotel ? $review->hotel->name : 'N/A' }}
                        </td>
                        <td class="py-3 px-4 text-center">
                            <div class="text-yellow-500 font-bold text-lg">★ {{ $review->rating }}</div>
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-700">
                            <div class="italic">"{{ $review->review_text }}"</div>
                            @if($review->image_url)
                                <div class="mt-2">
                                    <img src="{{ asset($review->image_url) }}" alt="Review Image" class="w-24 h-24 object-cover rounded shadow-sm border border-gray-200">
                                </div>
                            @endif
                        </td>
                        <td class="py-3 px-4 text-center">
                            <form action="{{ route('admin.reviews.destroy', $review->id) }}" method="POST" onsubmit="return confirm('Hapus ulasan ini?');">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="bg-red-500 hover:bg-red-600 text-white font-bold py-1 px-3 rounded text-xs">
                                    Hapus
                                </button>
                            </form>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="5" class="py-6 px-4 text-center text-gray-500">
                            Belum ada ulasan.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
