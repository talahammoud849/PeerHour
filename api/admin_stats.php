<?php
/*
 * Numbers behind the admin charts. A session counts as help given when it is
 * over and at least one student had reserved it.
 */
require __DIR__ . '/includes/bootstrap.php';

require_admin();
$given = "(SELECT s.slot_id, s.tutor_id, s.subject_id,
                  TIMESTAMPDIFF(MINUTE, s.starts_at, s.ends_at) AS minutes,
                  COUNT(*) AS seats
             FROM slots s JOIN reservations r ON r.slot_id = s.slot_id AND r.status = 'booked'
            WHERE s.status = 'open' AND s.ends_at <= ?
            GROUP BY s.slot_id, s.tutor_id, s.subject_id, s.starts_at, s.ends_at) g";

$helpers = query(
    "SELECT u.full_name, COUNT(*) AS sessions, SUM(g.seats) AS seats, SUM(g.minutes) AS minutes
       FROM $given JOIN users u ON u.user_id = g.tutor_id
      GROUP BY u.user_id, u.full_name",
    [now()]
)->fetchAll();
$subjects = query(
    "SELECT sub.code, sub.name, SUM(g.seats) AS seats
       FROM $given JOIN subjects sub ON sub.subject_id = g.subject_id
      GROUP BY sub.subject_id, sub.code, sub.name ORDER BY seats DESC, sub.code",
    [now()]
)->fetchAll();

// SUM() comes back as text, the app expects numbers
$numbers = fn (array $row) => array_map(fn ($v) => is_numeric($v) ? (int) $v : $v, $row);
success([
    'helpers' => array_map($numbers, $helpers),
    'subjects' => array_map($numbers, $subjects),
]);
