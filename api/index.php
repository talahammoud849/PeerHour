<?php
// Opening the API address in a browser shows whether it is online.
require __DIR__ . '/includes/bootstrap.php';

$rooms = (int) query('SELECT COUNT(*) FROM rooms')->fetchColumn();
success(['service' => 'PeerHour API', 'database' => 'connected', 'rooms' => $rooms, 'time' => now()]);
