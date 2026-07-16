<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Booking;
use Illuminate\Http\Request;

class AdminBookingController extends Controller
{
    /**
     * Display a listing of the bookings (transactions history).
     */
    public function index()
    {
        // Fetch all bookings, order by newest first, and load relationships (user, hotel)
        $bookings = Booking::with(['user', 'hotel'])->orderBy('created_at', 'desc')->get();

        return view('admin.bookings.index', compact('bookings'));
    }

    /**
     * Update the status of a booking.
     */
    public function updateStatus(Request $request, $id)
    {
        $request->validate([
            'status' => 'required|string|in:Sukses,Batal,Menunggu Pembayaran'
        ]);

        try {
            $booking = Booking::findOrFail($id);
            $booking->status = $request->status;
            $booking->save();

            return back()->with('success', "Status transaksi $id berhasil diubah menjadi {$request->status}.");
        } catch (\Exception $e) {
            return back()->with('error', "Gagal mengubah status: " . $e->getMessage());
        }
    }
}
