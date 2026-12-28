<?php
// The tutor's own profile, used to fill in the form when it is edited.
require __DIR__ . '/includes/bootstrap.php';

$user = require_student();
$profile = query('SELECT major, bio FROM tutors WHERE user_id = ?', [$user['user_id']])->fetch()
    ?: ['major' => '', 'bio' => ''];
$profile['subject_ids'] = query(
    'SELECT subject_id FROM tutor_subjects WHERE user_id = ?',
    [$user['user_id']]
)->fetchAll(PDO::FETCH_COLUMN);
success(['profile' => $profile]);
