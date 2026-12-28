<?php
// Subjects and rooms for the dropdown menus.
require __DIR__ . '/includes/bootstrap.php';

require_login();
success([
    'subjects' => query('SELECT subject_id, code, name FROM subjects ORDER BY code')->fetchAll(),
    'rooms' => query('SELECT room_id, name, building, capacity FROM rooms ORDER BY building, name')->fetchAll(),
]);
