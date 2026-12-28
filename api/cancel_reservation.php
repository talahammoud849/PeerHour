<?php
// Frees the student's seat. Possible until the session starts.
require __DIR__ . '/includes/bootstrap.php';

$user = require_student();
$reservationId = required_id('reservation_id', 'a reservation');

$cancelled = query(
    "UPDATE reservations r JOIN slots s ON s.slot_id = r.slot_id
        SET r.status = 'cancelled', r.cancelled_at = ?
      WHERE r.reservation_id = ? AND r.student_id = ? AND r.status = 'booked' AND s.starts_at > ?",
    [now(), $reservationId, $user['user_id'], now()]
)->rowCount();
if ($cancelled === 0) {
    throw new ApiError('This reservation can no longer be cancelled.', 409);
}
success();
