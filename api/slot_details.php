<?php
// One slot with the tutor's profile, shown before a student reserves it.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_student();
$slotId = required_id('slot_id', 'a slot');

$slot = query('SELECT ' . SLOT_COLUMNS . ' FROM slots s ' . SLOT_JOINS . ' WHERE s.slot_id = ?', [$slotId])->fetch();
if (!$slot || $slot['slot_status'] !== 'open') {
    throw new ApiError('This slot is no longer available.', 404);
}
$tutor = query('SELECT major, bio FROM tutors WHERE user_id = ?', [$slot['tutor_id']])->fetch();
$tutor['subjects'] = query(
    'SELECT s.code FROM tutor_subjects ts JOIN subjects s ON s.subject_id = ts.subject_id
      WHERE ts.user_id = ? ORDER BY s.code',
    [$slot['tutor_id']]
)->fetchAll(PDO::FETCH_COLUMN);
$tutor['sessions_given'] = (int) query(
    "SELECT COUNT(DISTINCT s.slot_id) FROM slots s
       JOIN reservations r ON r.slot_id = s.slot_id AND r.status = 'booked'
      WHERE s.tutor_id = ? AND s.status = 'open' AND s.ends_at <= ?",
    [$slot['tutor_id'], now()]
)->fetchColumn();

success(['slot' => with_timestamps([$slot])[0], 'tutor' => $tutor]);
