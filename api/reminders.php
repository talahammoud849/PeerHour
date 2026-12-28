<?php
/*
 * The reminders the phone should show: one hour before each reserved session,
 * for the student who reserved it and for the tutor who gives it. The app asks
 * for this list after every change and plans the notifications on the phone.
 */
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_login();
$limit = in_minutes(REMINDER_MINUTES); // sessions closer than this need no reminder
$reminders = [];

$add = function (int $id, array $slot, string $body) use (&$reminders): void {
    $reminders[] = [
        'id' => $id,
        'title' => $slot['subject_name'] . ' starts in 1 hour',
        'body' => $body,
        'remind_ts' => strtotime($slot['starts_at']) - REMINDER_MINUTES * 60,
    ];
};

$attending = query(
    'SELECT ' . SLOT_COLUMNS . ' FROM reservations r JOIN slots s ON s.slot_id = r.slot_id ' . SLOT_JOINS . "
      WHERE r.student_id = ? AND r.status = 'booked' AND s.status = 'open' AND s.starts_at > ?
      ORDER BY s.starts_at LIMIT 30",
    [$user['user_id'], $limit]
)->fetchAll();
foreach ($attending as $slot) {
    $add($slot['slot_id'] * 2, $slot, sprintf(
        '%s in %s, %s, with %s.',
        date('H:i', strtotime($slot['starts_at'])), $slot['room_name'], $slot['building'], $slot['tutor_name']
    ));
}

// The tutor's phone cannot know about a booking made while the app was closed,
// so every open slot is planned and the text says what was known at the time.
$teaching = query(
    'SELECT ' . SLOT_COLUMNS . ' FROM slots s ' . SLOT_JOINS . "
      WHERE s.tutor_id = ? AND s.status = 'open' AND s.starts_at > ?
      ORDER BY s.starts_at LIMIT 30",
    [$user['user_id'], $limit]
)->fetchAll();
foreach ($teaching as $slot) {
    $who = match ($slot['booked']) {
        0 => 'Open the app to see if anyone reserved it.',
        1 => '1 student reserved it.',
        default => $slot['booked'] . ' students reserved it.',
    };
    $add($slot['slot_id'] * 2 + 1, $slot, sprintf(
        'You are tutoring at %s in %s, %s. %s',
        date('H:i', strtotime($slot['starts_at'])), $slot['room_name'], $slot['building'], $who
    ));
}
success(['reminders' => $reminders]);
