<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin - Add New Hotel</title>
    <!-- Simple CDN for Tailwind CSS for fast styling as requested -->
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 p-8">

    <div class="max-w-4xl mx-auto bg-white p-8 rounded shadow">
        <h1 class="text-2xl font-bold mb-6">Tambah Hotel Baru</h1>

        @if(session('success'))
            <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded relative mb-4">
                {{ session('success') }}
            </div>
        @endif

        @if(session('error'))
            <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                {{ session('error') }}
            </div>
        @endif

        @if ($errors->any())
            <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4">
                <ul class="list-disc pl-5">
                    @foreach ($errors->all() as $error)
                        <li>{{ $error }}</li>
                    @endforeach
                </ul>
            </div>
        @endif

        <form action="{{ route('admin.hotels.store') }}" method="POST" enctype="multipart/form-data">
            @csrf

            <div class="grid grid-cols-2 gap-6">
                <!-- Basic Hotel Info -->
                <div>
                    <h2 class="text-lg font-semibold mb-4 border-b pb-2">Informasi Utama</h2>
                    
                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Nama Hotel</label>
                        <input type="text" name="name" value="{{ old('name') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Lokasi (Kota, Provinsi)</label>
                        <input type="text" name="location" value="{{ old('location') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Rating (0 - 5)</label>
                        <input type="number" step="0.1" name="rating" value="{{ old('rating', '4.0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Harga (Rupiah)</label>
                        <input type="number" name="price" value="{{ old('price') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Tipe Kamar (Pisahkan dengan koma)</label>
                        <input type="text" name="room_types" value="{{ old('room_types', 'Standard,Luxury') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required>
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Upload Gambar Hotel</label>
                        <input type="file" name="image" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline" required accept="image/*">
                    </div>
                </div>

                <!-- Features and Map Info -->
                <div>
                    <h2 class="text-lg font-semibold mb-4 border-b pb-2">Lokasi & Fitur</h2>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Latitude</label>
                        <input type="text" name="latitude" value="{{ old('latitude', '0.0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Longitude</label>
                        <input type="text" name="longitude" value="{{ old('longitude', '0.0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                    </div>

                    <div class="mb-4">
                        <label class="block text-gray-700 text-sm font-bold mb-2">Jarak dari Pusat (Meter)</label>
                        <input type="number" name="distance" value="{{ old('distance', '1000') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 leading-tight focus:outline-none focus:shadow-outline">
                    </div>

                    <h3 class="font-bold mt-6 mb-2">Fitur Hotel (Jumlah/Status)</h3>
                    
                    <div class="flex space-x-4 mb-4">
                        <div class="w-1/4">
                            <label class="block text-gray-700 text-xs font-bold mb-1">Aula</label>
                            <input type="number" name="aula" value="{{ old('aula', '0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 text-sm">
                        </div>
                        <div class="w-1/4">
                            <label class="block text-gray-700 text-xs font-bold mb-1">Gym</label>
                            <input type="number" name="gym" value="{{ old('gym', '0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 text-sm">
                        </div>
                        <div class="w-1/4">
                            <label class="block text-gray-700 text-xs font-bold mb-1">Spa</label>
                            <input type="number" name="spa" value="{{ old('spa', '0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 text-sm">
                        </div>
                        <div class="w-1/4">
                            <label class="block text-gray-700 text-xs font-bold mb-1">Kolam</label>
                            <input type="number" name="kolam" value="{{ old('kolam', '0') }}" class="shadow appearance-none border rounded w-full py-2 px-3 text-gray-700 text-sm">
                        </div>
                    </div>
                </div>
            </div>

            <div class="mt-8 flex justify-end">
                <button type="submit" class="bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-6 rounded focus:outline-none focus:shadow-outline">
                    Simpan Hotel
                </button>
            </div>
        </form>
    </div>

</body>
</html>
