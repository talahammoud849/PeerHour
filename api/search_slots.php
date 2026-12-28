<?php
/*
 * Slots that match the student's subject and preferred timing. It only returns
 * slots the student could really reserve: free seats, not their own, and no
 * overlap with what they already reserved or teach.
 */
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_student();
$me = $user['user_id'];

$from = parse_date(body()['date_from'] ?? null, 'Y-m-d');
$to = parse_date(body()['date_to'] ?? null, 'Y-m-d');
if ($from === null || $to === null || $to < $from) {
    throw new ApiError('Choose a first and a last date.');
}

$where = "s.status = 'open' AND s.starts_at > ? AND s.starts_at >= ? AND s.starts_at < ? AND s.tutor_id <> ?";
$params = [now(), $from->format('Y-m-d'), $to->modify('+1 day')->format('Y-m-d'), $me];

$subjectId = optional_id('subject_id');
if ($subjectId !== null) {
    $where .= ' AND s.subject_id = ?';
    $params[] = $subjectId;
}
// The preferred hours: the whole slot must fit between them.
foreach (['time_from' => 'TIME(s.starts_at) >= ?', 'time_to' => 'TIME(s.ends_at) <= ?'] as $field => $condition) {
    if (!empty(body()[$field])) {
        $time = parse_date(body()[$field], 'H:i') ?? throw new ApiError('Choose a valid time.');
        $where .= " AND $condition";
        $params[] = $time->format('H:i:s');
    }
}

$rows = query(
    'SELECT ' . SLOT_COLUMNS . ' FROM slots s ' . SLOT_JOINS . "
      WHERE $where
        AND NOT EXISTS (SELECT 1 FROM reservations r JOIN slots mine ON mine.slot_id = r.slot_id
              WHERE r.student_id = ? AND r.status = 'booked'
                AND mine.starts_at < s.ends_at AND mine.ends_at > s.starts_at)
        AND NOT EXISTS (SELECT 1 FROM slots own
              WHERE own.tutor_id = ? AND own.status = 'open'
                AND own.starts_at < s.ends_at AND own.ends_at > s.starts_at)
     HAVING booked < capacity
      ORDER BY s.starts_at, s.slot_id LIMIT 200",
    [...$params, $me, $me]
)->fetchAll();

success(['slots' => with_timestamps($rows)]);
