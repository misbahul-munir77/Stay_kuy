<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Hotel extends Model
{
    // Protect against mass assignment vulnerabilities but allow all for our internal api
    protected $guarded = [];

    // The table associated with the model.
    protected $table = 'hotels';

    protected $fillable = [
        'longitude',
        'distance',
        'room_types',
    ];

    // The primary key associated with the table.
    protected $primaryKey = 'id';

    // Indicates if the model's ID is auto-incrementing.
    public $incrementing = false;

    // The data type of the auto-incrementing ID.
    protected $keyType = 'string';

    // Establish relationship with HotelFeature
    public function feature()
    {
        return $this->hasOne(HotelFeature::class, 'hotel_id', 'id');
    }
}
