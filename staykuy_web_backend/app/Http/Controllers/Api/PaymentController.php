<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Midtrans\Config;
use Midtrans\Snap;
use Midtrans\Transaction as MidtransTransaction;
use Illuminate\Support\Facades\Log;
use App\Models\Booking;

class PaymentController extends Controller
{
    public function __construct()
    {
        Config::$serverKey = env('MIDTRANS_SERVER_KEY', 'SB-Mid-server-GwUP_WGbSyXsI11z1HMBd8vU');
        // Set to Development/Sandbox Environment (default). Set to true for Production Environment (accept real transaction).
        Config::$isProduction = env('MIDTRANS_IS_PRODUCTION', false);
        // Set sanitization on (default)
        Config::$isSanitized = true;
        // Set 3DS transaction for credit card to true
        Config::$is3ds = true;
    }

    public function charge(Request $request)
    {
        try {
            $data = $request->validate([
                'id' => 'required|string',
                'user_id' => 'required|string',
                'price' => 'required|numeric',
                'user_name' => 'nullable|string',
                'user_email' => 'nullable|string',
                'title' => 'required|string',
                'image' => 'nullable|string',
                'location' => 'nullable|string',
                'room_type' => 'nullable|string',
                'guest_name' => 'nullable|string',
                'room_info' => 'nullable|string',
                'check_in' => 'nullable|string',
                'check_out' => 'nullable|string',
                'duration' => 'nullable|string',
                'tax' => 'nullable|numeric',
                'discount' => 'nullable|numeric',
                'total' => 'required|numeric',
                'payment_method' => 'required|string',
            ]);

            $orderId = $data['id'];
            
            // Create pending booking
            Booking::firstOrCreate(
                ['id' => $orderId],
                [
                    'user_id' => $data['user_id'],
                    'hotel_id' => null, // null instead of 1 to avoid foreign key constraint error
                    'title' => $data['title'],
                    'image' => $data['image'] ?? null,
                    'location' => $data['location'] ?? null,
                    'room_type' => $data['room_type'] ?? null,
                    'guest_name' => $data['guest_name'] ?? null,
                    'room_info' => $data['room_info'] ?? null,
                    'check_in' => $data['check_in'] ?? null,
                    'check_out' => $data['check_out'] ?? null,
                    'duration' => $data['duration'] ?? 1,
                    'price' => $data['price'],
                    'tax' => $data['tax'] ?? 0,
                    'discount' => $data['discount'] ?? 0,
                    'total' => $data['total'],
                    'status' => 'Menunggu Pembayaran',
                    'payment_method' => $data['payment_method'],
                ]
            );
            
            $params = [
                'transaction_details' => [
                    'order_id' => $orderId,
                    'gross_amount' => (int)$data['price'],
                ],
                'customer_details' => [
                    'first_name' => $data['user_name'] ?? 'User',
                    'email' => $data['user_email'] ?? 'user@example.com',
                ],
                'item_details' => [
                    [
                        'id' => 'hotel-booking',
                        'price' => (int)$data['price'],
                        'quantity' => 1,
                        'name' => mb_substr($data['title'], 0, 50),
                    ]
                ]
            ];

            $snapToken = Snap::getSnapToken($params);
            
            // For redirect UI in Flutter, you can construct a standard redirect URL
            // using app.sandbox.midtrans.com/snap/v3/redirection/
            $redirectUrl = "https://app.sandbox.midtrans.com/snap/v3/redirection/" . $snapToken;
            
            if (Config::$isProduction) {
                $redirectUrl = "https://app.midtrans.com/snap/v3/redirection/" . $snapToken;
            }

            return response()->json([
                'token' => $snapToken,
                'redirect_url' => $redirectUrl
            ]);
            
        } catch (\Exception $e) {
            Log::error('Midtrans Charge Error: ' . $e->getMessage());
            return response()->json([
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function status($orderId)
    {
        try {
            $status = MidtransTransaction::status($orderId);
            
            $transactionStatus = $status->transaction_status;
            
            // Map Midtrans status to local booking status
            $bookingStatus = 'Menunggu Pembayaran';
            
            if ($transactionStatus == 'capture' || $transactionStatus == 'settlement') {
                $bookingStatus = 'Sukses';
            } else if ($transactionStatus == 'cancel' || $transactionStatus == 'deny' || $transactionStatus == 'expire') {
                $bookingStatus = 'Batal';
            }
            
            // Update the booking status in the database
            $booking = Booking::find($orderId);
            if ($booking) {
                $booking->status = $bookingStatus;
                $booking->save();
            }
            
            return response()->json([
                'transaction_status' => $transactionStatus,
                'bookingStatus' => $bookingStatus
            ]);
        } catch (\Exception $e) {
            Log::error('Midtrans Status Error: ' . $e->getMessage());
            return response()->json([
                'error' => $e->getMessage(),
                'bookingStatus' => 'Menunggu Pembayaran' // default fallback
            ]);
        }
    }
}
