<?php
// Removes an upcoming slot, as long as nobody reserved it.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_tutor();
$slotId = required_id('slot_id', 'a slot');

transaction(function () use ($user, $slotId): void {
    // the lock makes a student who is reserving right now wait for the result
    $slot = query('SELECT tutor_id, starts_at, status FROM slots WHERE slot_id = ? FOR UPDATE', [$slotId])->fetch();
    if (!$slot || $slot['tutor_id'] !== $user['user_id'] || $slot['status'] !== 'open') {
        throw new ApiError('This slot no longer exists.', 404);
    }
    if ($slot['starts_at'] <= now()) {
        throw new ApiError('This slot has already started, so it stays in the history.', 409);
    }
    if (booked_count($slotId) > 0) {
        throw new ApiError('Students reserved this slot, so it cannot be removed.', 409);
    }
    query("UPDATE slots SET status = 'removed' WHERE slot_id = ?", [$slotId]);
});
success();
