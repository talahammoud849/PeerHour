<?php
/*
 * Reserves a seat. The student's row and the slot's row stay locked until the
 * reservation is saved, so two people cannot both take the last seat and one
 * person cannot reserve two overlapping slots at the same moment.
 */
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_student();
$me = $user['user_id'];
$slotId = required_id('slot_id', 'a slot');

transaction(function () use ($me, $slotId): void {
    lock_user($me);
    $slot = query(
        'SELECT s.tutor_id, s.room_id, s.starts_at, s.ends_at, s.status FROM slots s WHERE s.slot_id = ? FOR UPDATE',
        [$slotId]
    )->fetch();
    if (!$slot || $slot['status'] !== 'open') {
        throw new ApiError('This slot is no longer available.', 404);
    }
    if ($slot['tutor_id'] === $me) {
        throw new ApiError('This is your own slot.', 409);
    }
    if ($slot['starts_at'] <= now()) {
        throw new ApiError('This slot has already started.', 409);
    }
    $mine = query(
        'SELECT reservation_id, status FROM reservations WHERE slot_id = ? AND student_id = ?',
        [$slotId, $me]
    )->fetch();
    if ($mine && $mine['status'] === 'booked') {
        throw new ApiError('You already reserved this slot.', 409);
    }
    if (attends_during($me, $slot['starts_at'], $slot['ends_at'])) {
        throw new ApiError('You already have a reservation at this time.', 409);
    }
    if (teaches_during($me, $slot['starts_at'], $slot['ends_at'])) {
        throw new ApiError('You are tutoring at this time.', 409);
    }
    $capacity = (int) query('SELECT capacity FROM rooms WHERE room_id = ?', [$slot['room_id']])->fetchColumn();
    if (booked_count($slotId) >= $capacity) {
        throw new ApiError('The last seat was just taken. Choose another slot.', 409);
    }

    if ($mine) {
        query(
            "UPDATE reservations SET status = 'booked', reserved_at = ?, cancelled_at = NULL WHERE reservation_id = ?",
            [now(), $mine['reservation_id']]
        );
    } else {
        query('INSERT INTO reservations (slot_id, student_id, reserved_at) VALUES (?, ?, ?)', [$slotId, $me, now()]);
    }
});
success();
