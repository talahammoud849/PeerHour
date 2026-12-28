<?php
/*
 * The scheduling rules of the project, written once and used by every page
 * that creates, changes or reserves a slot.
 *
 * Two time ranges overlap when each one starts before the other ends. A slot
 * that ends at 10:00 and one that starts at 10:00 do not overlap.
 */
declare(strict_types=1);

const MIN_SLOT_MINUTES = 30;

// Locks the user's row until the transaction ends. Two requests from the same
// person then run one after the other and cannot both pass the overlap checks.
function lock_user(int $userId): void
{
    query('SELECT user_id FROM users WHERE user_id = ? FOR UPDATE', [$userId]);
}

// Reads the start and end sent by the app and checks that they make sense.
function slot_times(): array
{
    $start = parse_date(body()['starts_at'] ?? null, 'Y-m-d H:i');
    $end = parse_date(body()['ends_at'] ?? null, 'Y-m-d H:i');
    if ($start === null || $end === null) {
        throw new ApiError('Choose a date, a start time and an end time.');
    }
    if ($start->getTimestamp() <= time()) {
        throw new ApiError('Choose a start time in the future.');
    }
    if ($start->format('Y-m-d') !== $end->format('Y-m-d') || $end <= $start) {
        throw new ApiError('The end time must be after the start time on the same day.');
    }
    if ($end->getTimestamp() - $start->getTimestamp() < MIN_SLOT_MINUTES * 60) {
        throw new ApiError('A slot must last at least ' . MIN_SLOT_MINUTES . ' minutes.');
    }
    return [$start->format('Y-m-d H:i:s'), $end->format('Y-m-d H:i:s')];
}

// True when the user already offers a slot that overlaps this time.
function teaches_during(int $userId, string $start, string $end, int $exceptSlot = 0): bool
{
    return (bool) query(
        "SELECT EXISTS (SELECT 1 FROM slots
          WHERE tutor_id = ? AND status = 'open' AND slot_id <> ?
            AND starts_at < ? AND ends_at > ?)",
        [$userId, $exceptSlot, $end, $start]
    )->fetchColumn();
}

// True when the user already has a reservation that overlaps this time.
function attends_during(int $userId, string $start, string $end): bool
{
    return (bool) query(
        "SELECT EXISTS (SELECT 1 FROM reservations r JOIN slots s ON s.slot_id = r.slot_id
          WHERE r.student_id = ? AND r.status = 'booked' AND s.status = 'open'
            AND s.starts_at < ? AND s.ends_at > ?)",
        [$userId, $end, $start]
    )->fetchColumn();
}

// True when another slot already uses the room during this time.
function room_taken(int $roomId, string $start, string $end, int $exceptSlot = 0): bool
{
    return (bool) query(
        "SELECT EXISTS (SELECT 1 FROM slots
          WHERE room_id = ? AND status = 'open' AND slot_id <> ?
            AND starts_at < ? AND ends_at > ?)",
        [$roomId, $exceptSlot, $end, $start]
    )->fetchColumn();
}

function booked_count(int $slotId): int
{
    return (int) query(
        "SELECT COUNT(*) FROM reservations WHERE slot_id = ? AND status = 'booked'",
        [$slotId]
    )->fetchColumn();
}

// The columns that describe a slot, shared by every page that lists slots.
const SLOT_COLUMNS = "s.slot_id, s.starts_at, s.ends_at, s.status AS slot_status,
    s.subject_id, sub.code AS subject_code, sub.name AS subject_name,
    s.room_id, rm.name AS room_name, rm.building, rm.capacity,
    s.tutor_id, tu.full_name AS tutor_name,
    (SELECT COUNT(*) FROM reservations b
      WHERE b.slot_id = s.slot_id AND b.status = 'booked') AS booked";

const SLOT_JOINS = 'JOIN subjects sub ON sub.subject_id = s.subject_id
    JOIN rooms rm ON rm.room_id = s.room_id
    JOIN users tu ON tu.user_id = s.tutor_id';

// Adds the exact moment of the start, so the phone can plan the reminder
// correctly whatever time zone it is set to.
function with_timestamps(array $rows): array
{
    return array_map(fn (array $row) => $row + [
        'starts_ts' => strtotime($row['starts_at']),
        'ends_ts' => strtotime($row['ends_at']),
    ], $rows);
}
