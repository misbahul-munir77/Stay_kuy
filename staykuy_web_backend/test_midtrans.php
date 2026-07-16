<?php
require 'vendor/autoload.php';
\Midtrans\Config::$serverKey='SB-Mid-server-GwUP_WGbSyXsI11z1HMBd8vU';
\Midtrans\Config::$isProduction=false;
try {
    $snap = \Midtrans\Snap::getSnapToken([
        'transaction_details' => [
            'order_id' => uniqid(),
            'gross_amount' => 10000
        ]
    ]);
    echo "SUCCESS: " . $snap;
} catch (Exception $e) {
    echo "ERROR: " . $e->getMessage();
}
