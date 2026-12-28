<?php
/*
 * Registration, step 2. Checks the emailed code. The app receives a ticket
 * that register.php accepts once, for the same address only.
 */
require __DIR__ . '/includes/bootstrap.php';

$email = email_field();
$code = text('code', 'the 6-digit code', 1, 10);

// Counting the attempt first means that parallel guesses are counted too.
$counted = query(
    'UPDATE email_checks SET attempts = attempts + 1
      WHERE email = ? AND expires_at > ? AND attempts < 5 AND ticket_hash IS NULL',
    [$email, now()]
)->rowCount();
if ($counted === 0) {
    throw new ApiError('This code is no longer valid. Go back and ask for a new one.');
}
$hash = query('SELECT code_hash FROM email_checks WHERE email = ?', [$email])->fetchColumn();
if ($hash === false || !password_verify($code, $hash)) {
    throw new ApiError('That code is not correct. Check the email and try again.');
}

$ticket = bin2hex(random_bytes(32));
query(
    'UPDATE email_checks SET ticket_hash = ?, expires_at = ? WHERE email = ?',
    [hash('sha256', $ticket), in_minutes(30), $email]
);
success(['ticket' => $ticket]);
