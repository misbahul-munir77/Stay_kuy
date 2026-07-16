<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\HotelController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Endpoint for mobile app to get hotels
Route::get('/hotels', [HotelController::class, 'index']);

// App endpoints
use App\Http\Controllers\Api\AppController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\BookingController;

Route::get('/favorites', [AppController::class, 'getFavorites']);
Route::post('/favorites/toggle', [AppController::class, 'toggleFavorite']);
Route::get('/notifications', [AppController::class, 'getNotifications']);
Route::post('/reviews', [AppController::class, 'storeReview']);
Route::get('/hotels/{hotel_id}/reviews', [AppController::class, 'getHotelReviews']);

Route::post('/users', [AppController::class, 'syncUser']);
Route::post('/users/{uid}/fcm', [AppController::class, 'updateFcmToken']);
Route::post('/users/{uid}/avatar', [AppController::class, 'updateAvatar']);
Route::get('/users/{uid}', [AppController::class, 'getUserStatus']);

// Payment endpoints
Route::post('/payments/charge', [PaymentController::class, 'charge']);
Route::get('/payments/status/{orderId}', [PaymentController::class, 'status']);

// Booking endpoints
Route::post('/bookings', [BookingController::class, 'store']);
Route::get('/bookings', [BookingController::class, 'index']);
Route::get('/bookings/{id}/receipt', [BookingController::class, 'receipt']);
Route::put('/bookings/{id}/status', [BookingController::class, 'updateStatus']);
