<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Hotel;
use App\Models\HotelFeature;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class AdminHotelController extends Controller
{
    /**
     * Display a listing of the hotels.
     */
    public function index()
    {
        $hotels = Hotel::with('feature')->orderBy('created_at', 'desc')->get();
        return view('admin.hotels.index', compact('hotels'));
    }

    /**
     * Show the form for creating a new hotel.
     */
    public function create()
    {
        return view('admin.hotels.create');
    }

    /**
     * Store a newly created hotel in storage.
     */
    public function store(Request $request)
    {
        // Basic validation
        $request->validate([
            'name' => 'required|string|max:255',
            'location' => 'required|string|max:255',
            'rating' => 'required|numeric|min:0|max:5',
            'price' => 'required|numeric|min:0',
            'image' => 'required|image|mimes:jpeg,png,jpg,gif|max:5048', // Image upload validation
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'distance' => 'nullable|integer',
            // Feature validation
            'aula' => 'nullable|integer|min:0',
            'gym' => 'nullable|integer|min:0',
            'spa' => 'nullable|integer|min:0',
            'kolam' => 'nullable|integer|min:0',
        ]);

        try {
            // Generate a unique ID for the hotel
            $hotelId = (string) Str::uuid();

            // Handle file upload
            $imageUrl = '';
            if ($request->hasFile('image')) {
                $image = $request->file('image');
                $filename = time() . '_' . $image->getClientOriginalName();
                // Save directly to public/img folder
                $image->move(public_path('img'), $filename);
                // Save path for database (e.g., 'img/filename.jpg')
                $imageUrl = 'img/' . $filename;
            }

            // Create the hotel
            $hotel = Hotel::create([
                'id' => $hotelId,
                'name' => $request->name,
                'location' => $request->location,
                'rating' => $request->rating,
                'price' => $request->price,
                'image_url' => $imageUrl,
                'latitude' => $request->latitude ?? 0.0,
                'longitude' => $request->longitude ?? 0.0,
                'distance' => $request->distance ?? 1000,
                'room_types' => $request->room_types ?? 'Standard,Luxury',
            ]);

            // Create the hotel features
            HotelFeature::create([
                'hotel_id' => $hotel->id,
                'aula' => $request->aula ?? 0,
                'gym' => $request->gym ?? 0,
                'spa' => $request->spa ?? 0,
                'kolam' => $request->kolam ?? 0,
            ]);

            return redirect()->route('admin.hotels.create')
                             ->with('success', 'Hotel and features added successfully!');
        } catch (\Exception $e) {
            return back()->withInput()->with('error', 'Error adding hotel: ' . $e->getMessage());
        }
    }

    /**
     * Show the form for editing the specified hotel.
     */
    public function edit($id)
    {
        $hotel = Hotel::with('feature')->findOrFail($id);
        return view('admin.hotels.edit', compact('hotel'));
    }

    /**
     * Update the specified hotel in storage.
     */
    public function update(Request $request, $id)
    {
        $hotel = Hotel::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:255',
            'location' => 'required|string|max:255',
            'rating' => 'required|numeric|min:0|max:5',
            'price' => 'required|numeric|min:0',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,gif|max:5048',
        ]);

        try {
            if ($request->hasFile('image')) {
                $image = $request->file('image');
                $filename = time() . '_' . $image->getClientOriginalName();
                $image->move(public_path('img'), $filename);
                $hotel->image_url = 'img/' . $filename;
            }

            $hotel->update([
                'name' => $request->name,
                'location' => $request->location,
                'rating' => $request->rating,
                'price' => $request->price,
                'room_types' => $request->room_types ?? 'Standard,Luxury',
            ]);

            $feature = HotelFeature::where('hotel_id', $hotel->id)->first();
            if ($feature) {
                $feature->update([
                    'aula' => $request->aula ?? 0,
                    'gym' => $request->gym ?? 0,
                    'spa' => $request->spa ?? 0,
                    'kolam' => $request->kolam ?? 0,
                ]);
            }

            return redirect()->route('admin.hotels.index')->with('success', 'Hotel berhasil diupdate!');
        } catch (\Exception $e) {
            return back()->withInput()->with('error', 'Error updating hotel: ' . $e->getMessage());
        }
    }

    /**
     * Remove the specified hotel from storage.
     */
    public function destroy($id)
    {
        try {
            $hotel = Hotel::findOrFail($id);
            $hotel->delete(); // Cascades delete to features, reviews, favorites due to DB constraints
            return redirect()->route('admin.hotels.index')->with('success', 'Hotel berhasil dihapus!');
        } catch (\Exception $e) {
            return back()->with('error', 'Gagal menghapus hotel: ' . $e->getMessage());
        }
    }
}
