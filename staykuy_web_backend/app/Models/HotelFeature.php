<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class HotelFeature extends Model
{
    protected $guarded = [];

    // The table associated with the model.
    protected $table = 'hotel_features';

    // The primary key associated with the table.
    protected $primaryKey = 'hotel_id';

    // Indicates if the model's ID is auto-incrementing.
    public $incrementing = false;

    // The data type of the auto-incrementing ID.
    protected $keyType = 'string';

    // Disable Laravel's default timestamps (created_at, updated_at)
    // because hotel_features doesn't have them in our SQL schema
    public $timestamps = false;

    // Establish relationship back to Hotel
    public function hotel()
    {
        return $this->belongsTo(Hotel::class, 'hotel_id', 'id');
    }
}
