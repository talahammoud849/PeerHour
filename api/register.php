<?php
// Registration, step 3. Creates the account, but only for a verified email.
require __DIR__ . '/includes/bootstrap.php';

$email = email_field();
$name = text('full_name', 'your full name', 2, 80);
$password = body()['password'] ?? '';
if (!is_string($password) || strlen($password) < 8 || strlen($password) > 72) {
    throw new ApiError('Choose a password with 8 to 72 characters.');
}
$ticket = body()['ticket'] ?? '';
$ticketHash = hash('sha256', is_string($ticket) ? $ticket : '');

$userId = transaction(function () use ($email, $name, $password, $ticketHash): int {
    $used = query(
        'DELETE FROM email_checks WHERE email = ? AND ticket_hash = ? AND expires_at > ?',
        [$email, $ticketHash, now()]
    )->rowCount();
    if ($used === 0) {
        throw new ApiError('Verify your email address first.', 403);
    }
    if (query('SELECT 1 FROM users WHERE email = ?', [$email])->fetchColumn()) {
        throw new ApiError('This email already has an account. Log in instead.', 409);
    }
    query(
        'INSERT INTO users (full_name, email, password_hash, created_at) VALUES (?, ?, ?, ?)',
        [$name, $email, password_hash($password, PASSWORD_DEFAULT), now()]
    );
    return (int) db()->lastInsertId();
});
success(['token' => start_session($userId), 'user' => public_user($userId)]);
