@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow max-w-4xl mx-auto">
    <div class="flex justify-between items-center mb-6 border-b pb-4">
        <h1 class="text-2xl font-bold">Edit Hotel: {{ $hotel->name }}</h1>
        <a href="{{ route('admin.hotels.index') }}" class="text-gray-500 hover:text-gray-700 font-bold transition">
            &larr; Kembali
        </a>
    </div>

    <form action="{{ route('admin.hotels.update', $hotel->id) }}" method="POST" enctype="multipart/form-data">
        @csrf
        @method('PUT')

        <div class="grid grid-cols-2 gap-6">
            <!-- Basic Hotel Info -->
            <div>
                <h2 class="text-lg font-semibold mb-4 border-b pb-2">Informasi Utama</h2>
                
                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Nama Hotel</label>
                    <input type="text" name="name" value="{{ old('name', $hotel->name) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Lokasi (Kota, Provinsi)</label>
                    <input type="text" name="location" value="{{ old('location', $hotel->location) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Rating (0 - 5)</label>
                    <input type="number" step="0.1" name="rating" value="{{ old('rating', $hotel->rating) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Harga (Rupiah)</label>
                    <input type="number" name="price" value="{{ old('price', $hotel->price) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Tipe Kamar (Pisahkan dengan koma)</label>
                    <input type="text" name="room_types" value="{{ old('room_types', $hotel->room_types ?? 'Standard,Luxury') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Ganti Gambar Hotel (Opsional)</label>
                    <input type="file" name="image" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" accept="image/*">
                    <p class="text-xs text-gray-500 mt-1">Kosongkan jika tidak ingin mengubah gambar.</p>
                </div>
            </div>

            <!-- Hotel Features -->
            <div>
                <h2 class="text-lg font-semibold mb-4 border-b pb-2">Fasilitas Tambahan</h2>
                
                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Aula (Jumlah)</label>
                    <input type="number" name="aula" value="{{ old('aula', $hotel->feature->aula ?? 0) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Gym (Jumlah)</label>
                    <input type="number" name="gym" value="{{ old('gym', $hotel->feature->gym ?? 0) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Spa (Jumlah)</label>
                    <input type="number" name="spa" value="{{ old('spa', $hotel->feature->spa ?? 0) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                </div>

                <div class="mb-4">
                    <label class="block text-gray-700 text-sm font-bold mb-2">Kolam Renang (Jumlah)</label>
                    <input type="number" name="kolam" value="{{ old('kolam', $hotel->feature->kolam ?? 0) }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                </div>
            </div>
        </div>

        <div class="mt-8 flex justify-end">
            <button type="submit" class="bg-yellow-500 hover:bg-yellow-600 text-white font-bold py-2 px-6 rounded focus:outline-none focus:shadow-outline">
                Simpan Perubahan
            </button>
        </div>
    </form>
</div>
@endsection
