<?php
// Everything the student reserved: upcoming, past and cancelled.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_student();
$rows = query(
    'SELECT r.reservation_id, r.status AS reservation_status, ' . SLOT_COLUMNS . '
       FROM reservations r JOIN slots s ON s.slot_id = r.slot_id ' . SLOT_JOINS . '
      WHERE r.student_id = ? ORDER BY s.starts_at',
    [$user['user_id']]
)->fetchAll();
success(['reservations' => with_timestamps($rows)]);
