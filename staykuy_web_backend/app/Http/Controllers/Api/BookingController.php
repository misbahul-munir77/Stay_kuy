<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Booking;
use Illuminate\Support\Facades\Log;

class BookingController extends Controller
{
    public function store(Request $request)
    {
        try {
            $data = $request->validate([
                'id' => 'required|string',
                'user_id' => 'required|string',
                'hotel_id' => 'nullable|string',
                'title' => 'required|string',
                'image' => 'nullable|string',
                'location' => 'nullable|string',
                'room_type' => 'nullable|string',
                'guest_name' => 'nullable|string',
                'room_info' => 'nullable|string',
                'check_in' => 'nullable|string',
                'check_out' => 'nullable|string',
                'duration' => 'nullable|string',
                'price' => 'nullable|numeric',
                'tax' => 'nullable|numeric',
                'discount' => 'nullable|numeric',
                'total' => 'required|numeric',
                'status' => 'required|string',
                'payment_method' => 'required|string',
            ]);

            $booking = Booking::create($data);

            return response()->json([
                'success' => true,
                'booking' => $booking
            ], 201);
        } catch (\Exception $e) {
            Log::error('Store Booking Error: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function index(Request $request)
    {
        try {
            $userId = $request->query('userId');
            
            if (!$userId) {
                return response()->json([], 400);
            }

            $bookings = Booking::where('user_id', $userId)
                                ->orderBy('created_at', 'desc')
                                ->get();

            return response()->json($bookings, 200);
        } catch (\Exception $e) {
            Log::error('Get Bookings Error: ' . $e->getMessage());
            return response()->json([], 500);
        }
    }

    public function updateStatus(Request $request, $id)
    {
        try {
            $data = $request->validate([
                'status' => 'required|string'
            ]);

            $booking = Booking::find($id);
            if (!$booking) {
                return response()->json(['success' => false, 'message' => 'Booking not found'], 404);
            }

            $booking->status = $data['status'];
            $booking->save();

            return response()->json([
                'success' => true,
                'message' => 'Status updated successfully',
                'booking' => $booking
            ]);
        } catch (\Exception $e) {
            Log::error('Update Booking Status Error: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function receipt($id)
    {
        $booking = Booking::find($id);
        
        if (!$booking) {
            return response('<h1>Booking Not Found</h1>', 404);
        }
        
        $priceFormat = 'Rp ' . number_format($booking->price ?? 0, 0, ',', '.');
        $taxFormat = 'Rp ' . number_format($booking->tax ?? 0, 0, ',', '.');
        $totalFormat = 'Rp ' . number_format($booking->total ?? 0, 0, ',', '.');
        
        $date = date('d M Y');
        
        $html = "
        <html>
        <head>
            <style>
                body { font-family: sans-serif; padding: 20px; color: #333; }
                .header { text-align: center; border-bottom: 2px solid #009BEB; padding-bottom: 10px; margin-bottom: 20px; }
                .header h1 { color: #009BEB; margin: 0; }
                .details { margin-bottom: 20px; }
                .details th { text-align: left; padding: 5px 10px 5px 0; color: #666; }
                .details td { padding: 5px 0; font-weight: bold; }
                .table { width: 100%; border-collapse: collapse; margin-top: 20px; }
                .table th, .table td { border-bottom: 1px solid #eee; padding: 10px 0; text-align: left; }
                .table th { color: #666; font-size: 14px; }
                .total-row td { font-weight: bold; font-size: 16px; border-bottom: none; }
                .footer { margin-top: 40px; text-align: center; color: #888; font-size: 12px; }
            </style>
        </head>
        <body>
            <div class='header'>
                <h1>STAYKUY</h1>
                <p>E-Receipt / Bukti Pembayaran</p>
            </div>
            
            <table class='details'>
                <tr><th>Order ID:</th><td>{$booking->id}</td></tr>
                <tr><th>Tanggal:</th><td>{$date}</td></tr>
                <tr><th>Status:</th><td style='color: green;'>{$booking->status}</td></tr>
                <tr><th>Metode Bayar:</th><td>{$booking->payment_method}</td></tr>
            </table>
            
            <h3>Detail Penginapan</h3>
            <table class='details'>
                <tr><th>Hotel:</th><td>{$booking->title}</td></tr>
                <tr><th>Tipe Kamar:</th><td>{$booking->room_type}</td></tr>
                <tr><th>Tamu:</th><td>{$booking->guest_name}</td></tr>
                <tr><th>Check In:</th><td>{$booking->check_in}</td></tr>
                <tr><th>Check Out:</th><td>{$booking->check_out}</td></tr>
                <tr><th>Durasi:</th><td>{$booking->duration}</td></tr>
            </table>
            
            <h3>Rincian Pembayaran</h3>
            <table class='table'>
                <tr>
                    <th>Deskripsi</th>
                    <th style='text-align: right;'>Jumlah</th>
                </tr>
                <tr>
                    <td>Harga Kamar (x{$booking->duration})</td>
                    <td style='text-align: right;'>{$priceFormat}</td>
                </tr>
                <tr>
                    <td>Pajak & Biaya</td>
                    <td style='text-align: right;'>{$taxFormat}</td>
                </tr>
                <tr class='total-row'>
                    <td style='padding-top: 20px;'>Total Pembayaran</td>
                    <td style='text-align: right; color: #009BEB; padding-top: 20px;'>{$totalFormat}</td>
                </tr>
            </table>
            
            <div class='footer'>
                <p>Terima kasih telah memesan melalui StayKuy.</p>
                <p>Simpan tanda terima ini sebagai bukti pembayaran yang sah.</p>
            </div>
        </body>
        </html>
        ";
        
        return response($html)->header('Content-Type', 'text/html');
    }
}
