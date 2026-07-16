@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow">
    <h1 class="text-2xl font-bold mb-6">Monitoring Transaksi (Bookings)</h1>
    
    <div class="overflow-x-auto">
        <table class="min-w-full bg-white border border-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">ID / Tanggal</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Pelanggan</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Hotel</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Check-In / Out</th>
                    <th class="py-3 px-4 border-b text-right text-xs font-semibold text-gray-600 uppercase">Total (Rp)</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Status</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                @forelse ($bookings as $booking)
                    <tr class="hover:bg-gray-50">
                        <td class="py-3 px-4">
                            <div class="text-xs font-mono text-gray-500">{{ $booking->id }}</div>
                            <div class="text-xs text-gray-400 mt-1">{{ $booking->created_at->format('d M Y H:i') }}</div>
                        </td>
                        <td class="py-3 px-4">
                            <div class="text-sm font-bold text-gray-900">{{ $booking->guest_name ?? ($booking->user ? $booking->user->name : 'N/A') }}</div>
                            <div class="text-xs text-gray-500">{{ $booking->user ? $booking->user->email : '' }}</div>
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-700">
                            {{ $booking->hotel ? $booking->hotel->name : $booking->title }}
                        </td>
                        <td class="py-3 px-4 text-xs text-gray-700">
                            In: <b>{{ $booking->check_in }}</b><br>
                            Out: <b>{{ $booking->check_out }}</b>
                        </td>
                        <td class="py-3 px-4 text-right text-sm font-bold text-gray-900">
                            {{ number_format($booking->total, 0, ',', '.') }}
                        </td>
                        <td class="py-3 px-4 text-center">
                            @if ($booking->status === 'Sukses')
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-green-100 text-green-800">
                                    Sukses
                                </span>
                            @elseif ($booking->status === 'Batal')
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-red-100 text-red-800">
                                    Batal
                                </span>
                            @else
                                <span class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-yellow-100 text-yellow-800">
                                    {{ $booking->status }}
                                </span>
                            @endif
                        </td>
                        <td class="py-3 px-4 text-center">
                            <div class="flex justify-center space-x-2">
                                @if($booking->status !== 'Sukses')
                                <form action="{{ route('admin.bookings.updateStatus', $booking->id) }}" method="POST">
                                    @csrf
                                    @method('PATCH')
                                    <input type="hidden" name="status" value="Sukses">
                                    <button type="submit" class="bg-green-500 hover:bg-green-600 text-white font-bold py-1 px-2 rounded text-xs" title="Setujui Pembayaran">
                                        ✓
                                    </button>
                                </form>
                                @endif

                                @if($booking->status !== 'Batal')
                                <form action="{{ route('admin.bookings.updateStatus', $booking->id) }}" method="POST" onsubmit="return confirm('Yakin ingin membatalkan pesanan ini?');">
                                    @csrf
                                    @method('PATCH')
                                    <input type="hidden" name="status" value="Batal">
                                    <button type="submit" class="bg-red-500 hover:bg-red-600 text-white font-bold py-1 px-2 rounded text-xs" title="Batalkan Pesanan">
                                        ✗
                                    </button>
                                </form>
                                @endif
                            </div>
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="7" class="py-6 px-4 text-center text-gray-500">
                            Belum ada transaksi saat ini.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
