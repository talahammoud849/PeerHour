<?php
// Checks the CAPTCHA and the password, then opens a session for 24 hours.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/captcha.php';

$email = email_field();
$password = body()['password'] ?? '';
require_captcha();

$user = query('SELECT user_id, password_hash FROM users WHERE email = ?', [$email])->fetch();
if (!$user || !is_string($password) || !password_verify($password, $user['password_hash'])) {
    throw new ApiError('The email or password is not correct.');
}
$userId = (int) $user['user_id'];
success(['token' => start_session($userId), 'user' => public_user($userId)]);
