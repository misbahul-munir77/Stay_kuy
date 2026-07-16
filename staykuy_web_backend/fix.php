<?php
require __DIR__.'/vendor/autoload.php';
$app = require_once __DIR__.'/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

$hotels = \App\Models\Hotel::all();

foreach(\App\Models\Booking::whereNull('hotel_id')->get() as $b) { 
    $h = $hotels->where('name', $b->title)->first(); 
    if($h) { 
        $b->hotel_id = $h->id; 
        $b->save(); 
    } 
} 

foreach(\App\Models\Review::get() as $r) { 
    $h = $hotels->where('name', $r->hotel_id)->first(); 
    if($h) { 
        $r->hotel_id = $h->id; 
        $r->save(); 
    } 
} 

echo "Fixed\n";
