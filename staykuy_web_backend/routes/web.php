<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return redirect('/admin/hotels');
});

use App\Http\Controllers\Web\AdminHotelController;
use App\Http\Controllers\Web\AdminBookingController;
use App\Http\Controllers\Web\AdminUserController;
use App\Http\Controllers\Web\AdminReviewController;
use App\Http\Controllers\Web\AdminNotificationController;
use App\Http\Controllers\Web\AdminFavoriteController;

Route::prefix('admin')->group(function () {
    Route::get('/hotels', [AdminHotelController::class, 'index'])->name('admin.hotels.index');
    Route::get('/hotels/create', [AdminHotelController::class, 'create'])->name('admin.hotels.create');
    Route::post('/hotels', [AdminHotelController::class, 'store'])->name('admin.hotels.store');
    Route::get('/hotels/{id}/edit', [AdminHotelController::class, 'edit'])->name('admin.hotels.edit');
    Route::put('/hotels/{id}', [AdminHotelController::class, 'update'])->name('admin.hotels.update');
    Route::delete('/hotels/{id}', [AdminHotelController::class, 'destroy'])->name('admin.hotels.destroy');
    
    // Booking / Transaction History
    Route::get('/bookings', [AdminBookingController::class, 'index'])->name('admin.bookings.index');
    Route::patch('/bookings/{id}/status', [AdminBookingController::class, 'updateStatus'])->name('admin.bookings.updateStatus');

    // Users
    Route::get('/users', [AdminUserController::class, 'index'])->name('admin.users.index');
    Route::post('/users/{uid}/toggle-block', [AdminUserController::class, 'toggleBlock'])->name('admin.users.toggleBlock');

    // Reviews
    Route::get('/reviews', [App\Http\Controllers\Web\AdminReviewController::class, 'index'])->name('admin.reviews.index');
    Route::delete('/reviews/{id}', [App\Http\Controllers\Web\AdminReviewController::class, 'destroy'])->name('admin.reviews.destroy');

    // Transactions
    Route::get('/transactions', [App\Http\Controllers\Web\AdminTransactionController::class, 'index'])->name('admin.transactions.index');

    // Notifications
    Route::get('/notifications', [AdminNotificationController::class, 'index'])->name('admin.notifications.index');
    Route::post('/notifications', [AdminNotificationController::class, 'store'])->name('admin.notifications.store');
    Route::delete('/notifications/{id}', [AdminNotificationController::class, 'destroy'])->name('admin.notifications.destroy');

    // Favorites (Analitik)
    Route::get('/favorites', [AdminFavoriteController::class, 'index'])->name('admin.favorites.index');
});
