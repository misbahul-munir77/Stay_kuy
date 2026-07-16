<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StayKuy Admin Panel</title>
    <!-- Tailwind CSS -->
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 font-sans min-h-screen">

    <!-- Navigation Bar -->
    <nav class="bg-blue-600 p-4 text-white shadow-md">
        <div class="max-w-7xl mx-auto flex justify-between items-center">
            <div class="font-bold text-xl">StayKuy Admin</div>
            <div class="space-x-4">
                <a href="{{ route('admin.hotels.index') }}" class="hover:text-blue-200">Hotels</a>
                <a href="{{ route('admin.bookings.index') }}" class="hover:text-blue-200">Pemesanan</a>
                <a href="{{ route('admin.transactions.index') }}" class="hover:text-blue-200">Transaksi</a>
                <a href="{{ route('admin.users.index') }}" class="hover:text-blue-200">Users</a>
                <a href="{{ route('admin.reviews.index') }}" class="hover:text-blue-200">Reviews</a>
                <a href="{{ route('admin.notifications.index') }}" class="hover:text-blue-200">Notifikasi</a>
                <a href="{{ route('admin.favorites.index') }}" class="hover:text-blue-200">Analitik</a>
            </div>
        </div>
    </nav>

    <!-- Flash Messages -->
    <div class="max-w-7xl mx-auto mt-6 px-4">
        @if(session('success'))
            <div class="bg-green-100 border-l-4 border-green-500 text-green-700 p-4 mb-4" role="alert">
                <p>{{ session('success') }}</p>
            </div>
        @endif
        @if(session('error'))
            <div class="bg-red-100 border-l-4 border-red-500 text-red-700 p-4 mb-4" role="alert">
                <p>{{ session('error') }}</p>
            </div>
        @endif
    </div>

    <!-- Main Content -->
    <main class="max-w-7xl mx-auto p-4">
        @yield('content')
    </main>

</body>
</html>
