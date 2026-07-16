@extends('admin.layout')

@section('content')
<div class="grid grid-cols-1 md:grid-cols-3 gap-6">
    <!-- Form Siaran Baru -->
    <div class="md:col-span-1">
        <div class="bg-white p-6 rounded shadow sticky top-6">
            <h2 class="text-xl font-bold mb-4 border-b pb-2">Buat Siaran Baru</h2>
            <form action="{{ route('admin.notifications.store') }}" method="POST">
                @csrf
                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Judul Notifikasi</label>
                    <input type="text" name="title" value="{{ old('title') }}" placeholder="Contoh: Diskon Liburan!" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>
                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Tipe</label>
                    <select name="type" class="shadow border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                        <option value="discount">Promo / Diskon</option>
                        <option value="info">Informasi</option>
                        <option value="alert">Peringatan Penting</option>
                    </select>
                </div>
                <div class="mb-6">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Isi Pesan</label>
                    <textarea name="body" rows="4" placeholder="Ketik pesan yang akan diterima seluruh pengguna..." class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>{{ old('body') }}</textarea>
                </div>
                <button type="submit" class="w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded focus:outline-none focus:shadow-outline flex justify-center items-center">
                    📢 Siarkan Sekarang
                </button>
            </form>
        </div>
    </div>

    <!-- Riwayat Notifikasi -->
    <div class="md:col-span-2">
        <div class="bg-white p-6 rounded shadow">
            <h1 class="text-2xl font-bold mb-6">Riwayat Siaran Notifikasi</h1>
            <div class="overflow-x-auto">
                <table class="min-w-full bg-white border border-gray-200">
                    <thead class="bg-gray-50">
                        <tr>
                            <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Waktu Siaran</th>
                            <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Judul & Isi</th>
                            <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Aksi</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-200">
                        @forelse($notifications as $notif)
                            <tr class="hover:bg-gray-50">
                                <td class="py-3 px-4 whitespace-nowrap text-sm text-gray-500">
                                    {{ $notif->created_at->format('d M Y, H:i') }}
                                </td>
                                <td class="py-3 px-4">
                                    <div class="text-sm font-bold text-gray-900">
                                        @if($notif->type === 'discount') 🏷️ 
                                        @elseif($notif->type === 'alert') ⚠️ 
                                        @else ℹ️ @endif
                                        {{ $notif->title }}
                                    </div>
                                    <div class="text-xs text-gray-700 mt-1">{{ $notif->body }}</div>
                                    <div class="text-[10px] text-gray-400 mt-1">Penerima: {{ $notif->user_id ? $notif->user->name : 'Semua Pengguna' }}</div>
                                </td>
                                <td class="py-3 px-4 text-center">
                                    <form action="{{ route('admin.notifications.destroy', $notif->id) }}" method="POST" onsubmit="return confirm('Hapus riwayat ini?');">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="text-red-500 hover:text-red-700 font-bold text-xs">
                                            Hapus
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="3" class="py-6 px-4 text-center text-gray-500">
                                    Belum ada riwayat siaran.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection
