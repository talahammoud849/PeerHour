<?php
/*
 * Adds an availability slot, or changes one when slot_id is sent.
 * The tutor's row and the room's row are locked while the rules are checked.
 */
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_tutor();
$me = $user['user_id'];
$slotId = optional_id('slot_id');
$subjectId = required_id('subject_id', 'a subject');
[$start, $end] = slot_times();
$roomId = required_id('room_id', 'a room');

transaction(function () use ($me, $slotId, $subjectId, $roomId, $start, $end): void {
    lock_user($me);
    if ($slotId !== null) {
        $slot = query('SELECT tutor_id, starts_at, status FROM slots WHERE slot_id = ? FOR UPDATE', [$slotId])->fetch();
        if (!$slot || $slot['tutor_id'] !== $me || $slot['status'] !== 'open') {
            throw new ApiError('This slot no longer exists.', 404);
        }
        if ($slot['starts_at'] <= now()) {
            throw new ApiError('This slot has already started, so it cannot change.', 409);
        }
        if (booked_count($slotId) > 0) {
            throw new ApiError('Students reserved this slot, so it cannot change.', 409);
        }
    }
    if (!query('SELECT room_id FROM rooms WHERE room_id = ? FOR UPDATE', [$roomId])->fetchColumn()) {
        throw new ApiError('This room does not exist.', 404);
    }
    if (!query('SELECT 1 FROM tutor_subjects WHERE user_id = ? AND subject_id = ?', [$me, $subjectId])->fetchColumn()) {
        throw new ApiError('Add this subject to your tutor profile first.');
    }
    if (teaches_during($me, $start, $end, $slotId ?? 0)) {
        throw new ApiError('You already have a slot that overlaps this time.', 409);
    }
    if (attends_during($me, $start, $end)) {
        throw new ApiError('You reserved a session with another tutor at this time.', 409);
    }
    if (room_taken($roomId, $start, $end, $slotId ?? 0)) {
        throw new ApiError('This room is already used at that time. Choose another room.', 409);
    }

    if ($slotId === null) {
        query(
            'INSERT INTO slots (tutor_id, subject_id, room_id, starts_at, ends_at, created_at) VALUES (?, ?, ?, ?, ?, ?)',
            [$me, $subjectId, $roomId, $start, $end, now()]
        );
    } else {
        query(
            'UPDATE slots SET subject_id = ?, room_id = ?, starts_at = ?, ends_at = ? WHERE slot_id = ?',
            [$subjectId, $roomId, $start, $end, $slotId]
        );
    }
});
success();
