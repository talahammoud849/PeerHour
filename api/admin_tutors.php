<?php
// Every student registered to help others, with subjects and upcoming slots.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

require_admin();
$tutors = query(
    'SELECT u.user_id, u.full_name, u.email, t.major, t.bio
       FROM tutors t JOIN users u ON u.user_id = t.user_id ORDER BY u.full_name'
)->fetchAll();
$subjects = query(
    'SELECT ts.user_id, s.code FROM tutor_subjects ts JOIN subjects s ON s.subject_id = ts.subject_id ORDER BY s.code'
)->fetchAll(PDO::FETCH_GROUP | PDO::FETCH_COLUMN);

$slots = [];
$rows = query(
    'SELECT ' . SLOT_COLUMNS . ' FROM slots s ' . SLOT_JOINS . "
      WHERE s.status = 'open' AND s.ends_at > ? ORDER BY s.starts_at",
    [now()]
)->fetchAll();
foreach (with_timestamps($rows) as $slot) {
    $slots[$slot['tutor_id']][] = $slot;
}
foreach ($tutors as &$tutor) {
    $tutor['subjects'] = $subjects[$tutor['user_id']] ?? [];
    $tutor['slots'] = $slots[$tutor['user_id']] ?? [];
}
success(['tutors' => $tutors]);
