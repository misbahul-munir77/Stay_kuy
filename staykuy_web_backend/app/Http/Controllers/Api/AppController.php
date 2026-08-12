<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Favorite;
use App\Models\Notification;
use App\Models\Review;
use App\Models\User;

class AppController extends Controller
{
    // ==========================================
    // FAVORITES
    // ==========================================
    public function getFavorites(Request $request)
    {
        $userId = $request->query('user_id');
        if (!$userId) return response()->json(['success' => false, 'message' => 'User ID required'], 400);

        $favorites = Favorite::with('hotel')->where('user_id', $userId)->get();
        return response()->json(['success' => true, 'data' => $favorites]);
    }

    public function toggleFavorite(Request $request)
    {
        $request->validate([
            'user_id' => 'required|string',
            'hotel_id' => 'required|string',
        ]);

        $favorite = Favorite::where('user_id', $request->user_id)
            ->where('hotel_id', $request->hotel_id)
            ->first();

        if ($favorite) {
            $favorite->delete();
            return response()->json(['success' => true, 'message' => 'Removed from favorites', 'is_favorite' => false]);
        } else {
            Favorite::create([
                'user_id' => $request->user_id,
                'hotel_id' => $request->hotel_id,
            ]);
            return response()->json(['success' => true, 'message' => 'Added to favorites', 'is_favorite' => true]);
        }
    }

    // ==========================================
    // NOTIFICATIONS
    // ==========================================
    public function getNotifications(Request $request)
    {
        $userId = $request->query('user_id');
        if (!$userId) return response()->json(['success' => false, 'message' => 'User ID required'], 400);

        // Get notifications for this specific user OR broadcast (user_id is null)
        $notifications = Notification::where('user_id', $userId)
            ->orWhereNull('user_id')
            ->orderBy('created_at', 'desc')
            ->get();
            
        return response()->json(['success' => true, 'data' => $notifications]);
    }

    // ==========================================
    // REVIEWS
    // ==========================================
    public function storeReview(Request $request)
    {
        $request->validate([
            'user_id' => 'required|string',
            'rating' => 'required|numeric|min:1|max:5',
            'review_text' => 'required|string',
        ]);

        try {
            $bookingId = $request->booking_id ?? 'unknown';
            $hotelId = $request->hotel_id ?? 'unknown';

            $booking = \App\Models\Booking::find($bookingId);
            if ($booking && $booking->hotel_id) {
                $hotelId = $booking->hotel_id;
            } else {
                // FALLBACK: if hotelId is not UUID but a name (from older app version)
                $hotelByName = \App\Models\Hotel::where('name', $hotelId)->first();
                if ($hotelByName) {
                    $hotelId = $hotelByName->id;
                }
            }

            // Handle Image Upload
            $imageUrl = null;
            if ($request->hasFile('image')) {
                $file = $request->file('image');
                $filename = time() . '_' . $file->getClientOriginalName();
                $path = $file->storeAs('reviews', $filename, 'public');
                $imageUrl = 'storage/reviews/' . $filename;
            }

            // Create the review
            $review = Review::create([
                'booking_id' => $bookingId,
                'user_id' => $request->user_id,
                'hotel_id' => $hotelId, // Auto fill hotel_id from booking if found, else fallback
                'rating' => $request->rating,
                'review_text' => $request->review_text,
                'image_url' => $imageUrl,
            ]);

            return response()->json(['success' => true, 'message' => 'Review submitted successfully', 'data' => $review]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }

    public function getHotelReviews($hotel_id)
    {
        $reviews = Review::with('user')
                    ->where('hotel_id', $hotel_id)
                    ->orderBy('created_at', 'desc')
                    ->get();

        return response()->json(['success' => true, 'data' => $reviews]);
    }
    // ==========================================
    // USERS
    // ==========================================
    public function syncUser(Request $request)
    {
        $request->validate([
            'uid' => 'required|string',
            'email' => 'required|string|email',
            'name' => 'required|string',
        ]);

        try {
            $user = \App\Models\User::where('uid', $request->uid)->first();
            $dataToUpdate = [
                'name' => $request->name,
                'email' => $request->email,
                'phone' => $request->phone,
                'address' => $request->address,
                'provider' => $request->provider ?? 'password',
                'username' => $request->username,
                'gender' => $request->gender,
            ];
            
            // Hanya update photo_url jika ada kiriman foto baru
            if ($request->has('photoUrl') && $request->photoUrl != null) {
                $dataToUpdate['photo_url'] = $request->photoUrl;
            }

            if ($user) {
                $user->update($dataToUpdate);
            } else {
                $dataToUpdate['uid'] = $request->uid;
                $user = \App\Models\User::create($dataToUpdate);
            }

            return response()->json(['success' => true, 'message' => 'User synced', 'data' => $user]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }

    public function getUserStatus($uid)
    {
        $user = \App\Models\User::find($uid);
        if ($user) {
            return response()->json($user);
        }
        return response()->json(['message' => 'User not found'], 404);
    }

    public function updateFcmToken(Request $request, $uid)
    {
        $request->validate([
            'token' => 'required|string',
        ]);

        try {
            $user = \App\Models\User::find($uid);
            if (!$user) {
                return response()->json(['success' => false, 'message' => 'User not found'], 404);
            }

            $user->fcm_token = $request->token;
            $user->save();

            return response()->json(['success' => true, 'message' => 'FCM Token updated successfully']);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }

    public function updateAvatar(Request $request, $uid)
    {
        $request->validate([
            'avatar' => 'required|string',
        ]);

        try {
            $user = \App\Models\User::find($uid);
            if (!$user) {
                return response()->json(['success' => false, 'message' => 'User not found'], 404);
            }

            $imageName = time().'_'.uniqid().'.jpg';
            $imagePath = public_path('img/'.$imageName);
            $imageData = base64_decode($request->avatar);
            
            // Save the image
            file_put_contents($imagePath, $imageData);
            
            $relativeUrl = 'img/'.$imageName;
            $user->photo_url = $relativeUrl;
            $user->save();

            return response()->json(['success' => true, 'message' => 'Avatar updated', 'photoUrl' => '/'.$relativeUrl]);
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 500);
        }
    }
}
