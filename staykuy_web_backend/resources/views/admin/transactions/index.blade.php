@extends('admin.layout')

@section('content')
<div class="bg-white p-8 rounded shadow">
    <div class="flex justify-between items-center mb-6">
        <h1 class="text-2xl font-bold">Riwayat Transaksi Pemesanan</h1>
    </div>

    <div class="overflow-x-auto">
        <table class="min-w-full bg-white border border-gray-200">
            <thead class="bg-gray-50">
                <tr>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">ID Transaksi</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Pelanggan</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Total Harga</th>
                    <th class="py-3 px-4 border-b text-left text-xs font-semibold text-gray-600 uppercase">Metode</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Status</th>
                    <th class="py-3 px-4 border-b text-center text-xs font-semibold text-gray-600 uppercase">Tanggal</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-200">
                @forelse($transactions as $trx)
                    <tr class="hover:bg-gray-50">
                        <td class="py-3 px-4 text-sm font-bold text-gray-900">
                            {{ $trx->id }}
                        </td>
                        <td class="py-3 px-4">
                            <div class="text-sm text-gray-900">{{ $trx->user ? $trx->user->name : $trx->guest_name }}</div>
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-900 font-semibold">
                            Rp {{ number_format($trx->total, 0, ',', '.') }}
                        </td>
                        <td class="py-3 px-4 text-sm text-gray-600">
                            {{ $trx->payment_method }}
                        </td>
                        <td class="py-3 px-4 text-center">
                            @if(strtolower($trx->status) == 'sukses' || strtolower($trx->status) == 'selesai')
                                <span class="bg-green-100 text-green-800 text-xs font-semibold px-2.5 py-0.5 rounded">Berhasil</span>
                            @elseif(strtolower($trx->status) == 'batal')
                                <span class="bg-red-100 text-red-800 text-xs font-semibold px-2.5 py-0.5 rounded">Batal</span>
                            @else
                                <span class="bg-yellow-100 text-yellow-800 text-xs font-semibold px-2.5 py-0.5 rounded">{{ $trx->status }}</span>
                            @endif
                        </td>
                        <td class="py-3 px-4 text-center text-sm text-gray-500">
                            {{ $trx->created_at->format('d M Y H:i') }}
                        </td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" class="py-6 px-4 text-center text-gray-500">
                            Belum ada transaksi.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>
@endsection
