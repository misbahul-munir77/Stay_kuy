@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow">
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-bold">Manajemen Pengguna</h1>
    </div>

    <div class="overflow-x-auto">
        <table class="min-w-full bg-white border border-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Profil Pengguna</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Role</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Status</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                @foreach($users as $user)
                    <tr class="hover:bg-gray-50">
                        <td class="py-3 px-4">
                            <div class="flex items-center">
                                @if($user->photo_url)
                                    @php
                                        $url = $user->photo_url;
                                        // Paksa URL ngrok menjadi local asset agar tidak diblokir halaman warning ngrok
                                        if (str_contains($url, 'ngrok-free.dev/img/')) {
                                            $url = explode('ngrok-free.dev', $url)[1]; // Ambil bagian /img/...
                                        }
                                        $photoUrl = str_starts_with($url, 'http') ? $url : asset($url);
                                    @endphp
                                    <img src="{{ $photoUrl }}" alt="Avatar" 
                                         class="h-10 w-10 rounded-full object-cover mr-3 border border-gray-200 shadow-sm cursor-pointer hover:opacity-80 transition" 
                                         onclick="openModal(this.src)"
                                         onerror="this.onerror=null; this.outerHTML='<div class=\'h-10 w-10 rounded-full bg-blue-100 flex items-center justify-center mr-3 text-blue-600 font-bold border border-blue-200 shadow-sm\'>{{ strtoupper(substr($user->name, 0, 1)) }}</div>';">
                                @else
                                    <div class="h-10 w-10 rounded-full bg-blue-100 flex items-center justify-center mr-3 text-blue-600 font-bold border border-blue-200 shadow-sm">
                                        {{ strtoupper(substr($user->name, 0, 1)) }}
                                    </div>
                                @endif
                                <div>
                                    <div class="text-sm font-bold text-gray-900">{{ $user->name }}</div>
                                    <div class="text-xs text-gray-500">{{ $user->email }}</div>
                                </div>
                            </div>
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-700">
                            {{ ucfirst($user->role) }}
                        </td>
                        <td class="py-3 px-4 text-center">
                            @if($user->is_blocked)
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-red-100 text-red-800">
                                    Diblokir
                                </span>
                            @else
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">
                                    Aktif
                                </span>
                            @endif
                        </td>
                        <td class="py-3 px-4 text-center">
                            <form action="{{ route('admin.users.toggleBlock', $user->uid) }}" method="POST" onsubmit="return confirm('Apakah Anda yakin?');">
                                @csrf
                                <button type="submit" class="text-xs font-bold py-1 px-3 rounded {{ $user->is_blocked ? 'bg-green-500 hover:bg-green-600 text-white' : 'bg-red-500 hover:bg-red-600 text-white' }}">
                                    {{ $user->is_blocked ? 'Aktifkan' : 'Blokir' }}
                                </button>
                            </form>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>

<!-- Modal Image Preview -->
<div id="imageModal" class="fixed inset-0 z-50 hidden bg-black bg-opacity-75 flex items-center justify-center" onclick="closeModal()">
    <span class="absolute top-5 right-8 text-white text-4xl font-bold cursor-pointer">&times;</span>
    <img id="modalImage" class="max-w-full max-h-full rounded shadow-lg border-4 border-white" src="">
</div>

<script>
    function openModal(src) {
        document.getElementById('modalImage').src = src;
        document.getElementById('imageModal').classList.remove('hidden');
    }
    
    function closeModal() {
        document.getElementById('imageModal').classList.add('hidden');
    }
</script>
@endsection
