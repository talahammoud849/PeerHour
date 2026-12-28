<?php
// Registers the student as a peer tutor, or updates the tutor's profile.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/rules.php';

$user = require_student();
$me = $user['user_id'];
$major = text('major', 'your major', 2, 80);
$bio = text('bio', 'your introduction', 0, 400);

$ids = body()['subject_ids'] ?? [];
$ids = is_array($ids) ? array_values(array_unique(array_filter($ids, 'is_int'))) : [];
if ($ids === []) {
    throw new ApiError('Choose at least one subject you can help with.');
}
$marks = implode(',', array_fill(0, count($ids), '?'));
$known = (int) query("SELECT COUNT(*) FROM subjects WHERE subject_id IN ($marks)", $ids)->fetchColumn();
if ($known !== count($ids)) {
    throw new ApiError('One of the subjects does not exist.', 400);
}

transaction(function () use ($me, $major, $bio, $ids, $marks): void {
    lock_user($me);
    $needed = query(
        "SELECT DISTINCT sub.code FROM slots s JOIN subjects sub ON sub.subject_id = s.subject_id
          WHERE s.tutor_id = ? AND s.status = 'open' AND s.ends_at > ? AND s.subject_id NOT IN ($marks)",
        [$me, now(), ...$ids]
    )->fetchAll(PDO::FETCH_COLUMN);
    if ($needed) {
        throw new ApiError('Remove your upcoming ' . implode(', ', $needed) . ' slots before dropping the subject.', 409);
    }
    query(
        'INSERT INTO tutors (user_id, major, bio, created_at) VALUES (?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE major = VALUES(major), bio = VALUES(bio)',
        [$me, $major, $bio, now()]
    );
    query('DELETE FROM tutor_subjects WHERE user_id = ?', [$me]);
    foreach ($ids as $id) {
        query('INSERT INTO tutor_subjects (user_id, subject_id) VALUES (?, ?)', [$me, $id]);
    }
});
success(['user' => public_user($me)]);
