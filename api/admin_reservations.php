<?php
// Reservation history, filtered by date, subject, room and state.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

require_admin();
$where = ['1 = 1'];
$params = [];

if (!empty(body()['date_from'])) {
    $from = parse_date(body()['date_from'], 'Y-m-d') ?? throw new ApiError('Choose a valid first date.');
    $where[] = 's.starts_at >= ?';
    $params[] = $from->format('Y-m-d');
}
if (!empty(body()['date_to'])) {
    $to = parse_date(body()['date_to'], 'Y-m-d') ?? throw new ApiError('Choose a valid last date.');
    $where[] = 's.starts_at < ?';
    $params[] = $to->modify('+1 day')->format('Y-m-d');
}
foreach (['subject_id' => 's.subject_id', 'room_id' => 's.room_id'] as $field => $column) {
    $id = optional_id($field);
    if ($id !== null) {
        $where[] = "$column = ?";
        $params[] = $id;
    }
}
switch (body()['state'] ?? 'all') {
    case 'active':
        $where[] = "r.status = 'booked' AND s.ends_at > ?";
        $params[] = now();
        break;
    case 'past':
        $where[] = "r.status = 'booked' AND s.ends_at <= ?";
        $params[] = now();
        break;
    case 'cancelled':
        $where[] = "r.status = 'cancelled'";
        break;
}

$rows = query(
    'SELECT r.reservation_id, r.status AS reservation_status, st.full_name AS student_name, ' . SLOT_COLUMNS . '
       FROM reservations r JOIN slots s ON s.slot_id = r.slot_id ' . SLOT_JOINS . '
       JOIN users st ON st.user_id = r.student_id
      WHERE ' . implode(' AND ', $where) . '
      ORDER BY s.starts_at DESC, r.reservation_id DESC LIMIT 300',
    $params
)->fetchAll();
success(['reservations' => with_timestamps($rows)]);
