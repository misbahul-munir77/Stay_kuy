<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use Illuminate\Http\Request;
use App\Models\User;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification as FirebaseNotification;
use Kreait\Laravel\Firebase\Facades\Firebase;

class AdminNotificationController extends Controller
{
    public function index()
    {
        $notifications = Notification::with('user')->orderBy('created_at', 'desc')->get();
        return view('admin.notifications.index', compact('notifications'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string',
            'type' => 'required|string',
        ]);

        try {
            // If user_id is null, it acts as a broadcast to all users
            Notification::create([
                'user_id' => null, // Broadcast
                'title' => $request->title,
                'body' => $request->body,
                'type' => $request->type,
                'is_read' => false
            ]);

            // Dispatch FCM Push Notification
            $tokens = User::whereNotNull('fcm_token')->pluck('fcm_token')->toArray();
            
            if (!empty($tokens)) {
                $messaging = Firebase::messaging();
                $message = CloudMessage::new()
                    ->withNotification(FirebaseNotification::create($request->title, $request->body))
                    ->withData(['type' => $request->type]);

                // sendMulticast handles up to 500 tokens at a time
                $chunks = array_chunk($tokens, 500);
                foreach ($chunks as $chunk) {
                    $messaging->sendMulticast($message, $chunk);
                }
            }

            return back()->with('success', 'Notifikasi berhasil disiarkan ke semua pengguna!');
        } catch (\Exception $e) {
            return back()->withInput()->with('error', 'Gagal menyiarkan notifikasi: ' . $e->getMessage());
        }
    }

    public function destroy($id)
    {
        try {
            $notification = Notification::findOrFail($id);
            $notification->delete();
            return back()->with('success', 'Riwayat notifikasi dihapus.');
        } catch (\Exception $e) {
            return back()->with('error', 'Gagal menghapus notifikasi: ' . $e->getMessage());
        }
    }
}
