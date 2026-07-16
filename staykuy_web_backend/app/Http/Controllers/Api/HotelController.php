<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Hotel;
use Illuminate\Http\Request;

class HotelController extends Controller
{
    /**
     * Get list of all hotels with their features.
     * This endpoint is intended for the Flutter mobile app.
     */
    public function index(Request $request)
    {
        try {
            $userLat = $request->query('lat');
            $userLng = $request->query('lng');
            $search = $request->query('search');
            $maxDistance = $request->query('distance');
            $minPrice = $request->query('minPrice');
            $maxPrice = $request->query('maxPrice');

            $query = Hotel::with('feature');

            if ($search) {
                $query->where('name', 'like', '%' . $search . '%')
                      ->orWhere('location', 'like', '%' . $search . '%');
            }

            $hotels = $query->get()->map(function($hotel) use ($userLat, $userLng) {
                $calculatedDistance = $hotel->distance;

                if ($userLat && $userLng && $hotel->latitude && $hotel->longitude) {
                    $earthRadius = 6371; // Radius of earth in kilometers
                    $latFrom = deg2rad($userLat);
                    $lonFrom = deg2rad($userLng);
                    $latTo = deg2rad($hotel->latitude);
                    $lonTo = deg2rad($hotel->longitude);

                    $latDelta = $latTo - $latFrom;
                    $lonDelta = $lonTo - $lonFrom;

                    $angle = 2 * asin(sqrt(pow(sin($latDelta / 2), 2) +
                        cos($latFrom) * cos($latTo) * pow(sin($lonDelta / 2), 2)));
                    $calculatedDistance = $angle * $earthRadius;
                }

                return [
                    'id' => $hotel->id,
                    'name' => $hotel->name,
                    'location' => $hotel->location,
                    'rating' => (float) $hotel->rating,
                    'price' => (float) $hotel->price,
                    'image_url' => $hotel->image_url,
                    'latitude' => (float) $hotel->latitude,
                    'longitude' => (float) $hotel->longitude,
                    'distance' => (float) $calculatedDistance,
                    'aula' => $hotel->feature ? (int) $hotel->feature->aula : 0,
                    'gym' => $hotel->feature ? (int) $hotel->feature->gym : 0,
                    'spa' => $hotel->feature ? (int) $hotel->feature->spa : 0,
                    'kolam' => $hotel->feature ? (int) $hotel->feature->kolam : 0,
                ];
            });

            // Filtering manually for things that require calculated distance
            if ($maxDistance) {
                $hotels = $hotels->filter(function ($h) use ($maxDistance) {
                    return $h['distance'] <= $maxDistance;
                });
            }
            if ($minPrice) {
                $hotels = $hotels->where('price', '>=', $minPrice);
            }
            if ($maxPrice) {
                $hotels = $hotels->where('price', '<=', $maxPrice);
            }

            if ($request->query('aula')) $hotels = $hotels->where('aula', '>', 0);
            if ($request->query('gym')) $hotels = $hotels->where('gym', '>', 0);
            if ($request->query('spa')) $hotels = $hotels->where('spa', '>', 0);
            if ($request->query('kolam')) $hotels = $hotels->where('kolam', '>', 0);

            // Sort by distance if location provided
            if ($userLat && $userLng) {
                $hotels = $hotels->sortBy('distance')->values();
            } else {
                $hotels = $hotels->values();
            }

            return response()->json([
                'success' => true,
                'message' => 'Hotels retrieved successfully',
                'data' => $hotels
            ], 200);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve hotels: ' . $e->getMessage()
            ], 500);
        }
    }
}
