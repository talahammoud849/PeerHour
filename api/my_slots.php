<?php
// The tutor's slots, each with the students who reserved it.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_tutor();
$slots = with_timestamps(query(
    'SELECT ' . SLOT_COLUMNS . ' FROM slots s ' . SLOT_JOINS . "
      WHERE s.tutor_id = ? AND s.status = 'open' ORDER BY s.starts_at",
    [$user['user_id']]
)->fetchAll());

$students = query(
    "SELECT r.slot_id, u.full_name, u.email FROM reservations r
       JOIN slots s ON s.slot_id = r.slot_id JOIN users u ON u.user_id = r.student_id
      WHERE s.tutor_id = ? AND r.status = 'booked' ORDER BY u.full_name",
    [$user['user_id']]
)->fetchAll(PDO::FETCH_GROUP);
foreach ($slots as &$slot) {
    $slot['students'] = $students[$slot['slot_id']] ?? [];
}
success(['slots' => $slots]);
