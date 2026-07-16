<?php
require 'vendor/autoload.php';
$app = require_once 'bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

foreach(['unknown', 'exp1', 'exp2', 'exp3', 'exp4', 'exp5', 'exp6'] as $hid) {
    App\Models\Hotel::firstOrCreate(
        ['id' => $hid],
        [
            'name' => 'Dummy Hotel ' . $hid,
            'location' => 'Dummy Location',
            'price' => 100000,
            'rating' => 4.5,
            'image_url' => 'assets/images/hotel1.jpg'
        ]
    );
}

App\Models\User::firstOrCreate(
    ['uid' => 'dummy_user_id'],
    [
        'name' => 'Dummy User',
        'email' => 'dummy@example.com',
        'password' => bcrypt('password')
    ]
);

App\Models\Booking::firstOrCreate(
    ['id' => 'unknown'],
    [
        'user_id' => 'dummy_user_id',
        'hotel_id' => 'unknown',
        'check_in' => '2026-06-01',
        'check_out' => '2026-06-05',
        'total_price' => 100000,
        'status' => 'completed'
    ]
);
echo "Done\n";
