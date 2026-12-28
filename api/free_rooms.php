<?php
// Rooms that no other slot uses during the time the tutor picked.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

require_tutor();
[$start, $end] = slot_times();
$rooms = query(
    "SELECT rm.room_id, rm.name, rm.building, rm.capacity FROM rooms rm
      WHERE NOT EXISTS (SELECT 1 FROM slots s
            WHERE s.room_id = rm.room_id AND s.status = 'open' AND s.slot_id <> ?
              AND s.starts_at < ? AND s.ends_at > ?)
      ORDER BY rm.building, rm.name",
    [optional_id('slot_id') ?? 0, $end, $start]
)->fetchAll();
success(['rooms' => $rooms]);
