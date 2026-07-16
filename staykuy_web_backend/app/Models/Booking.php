<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Booking extends Model
{
    // The bookings table uses a custom string ID (e.g. 'ord-1234')
    public $incrementing = false;
    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'user_id',
        'hotel_id',
        'title',
        'image',
        'location',
        'room_type',
        'guest_name',
        'room_info',
        'check_in',
        'check_out',
        'duration',
        'price',
        'tax',
        'discount',
        'total',
        'status',
        'payment_method'
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', 'uid'); // Assuming User model maps 'uid'
    }

    public function hotel()
    {
        return $this->belongsTo(Hotel::class, 'hotel_id', 'id');
    }
}
