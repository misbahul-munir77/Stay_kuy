<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Favorite;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminFavoriteController extends Controller
{
    public function index()
    {
        // Get the top most favorited hotels
        $favoriteStats = Favorite::select('hotel_id', DB::raw('count(*) as total_favorites'))
            ->with('hotel')
            ->groupBy('hotel_id')
            ->orderBy('total_favorites', 'desc')
            ->get();

        // Get recent favorite activity
        $recentFavorites = Favorite::with(['user', 'hotel'])
            ->orderBy('created_at', 'desc')
            ->limit(10)
            ->get();

        return view('admin.favorites.index', compact('favoriteStats', 'recentFavorites'));
    }
}
