<?php
/*
 * Registration, step 1. Checks the CAPTCHA, then emails a 6-digit code.
 * Only someone who can open that inbox can continue, which proves that the
 * address exists.
 */
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/captcha.php';
require __DIR__ . '/includes/mailer.php';

$email = email_field();
require_captcha();

if (query('SELECT 1 FROM users WHERE email = ?', [$email])->fetchColumn()) {
    throw new ApiError('This email already has an account. Log in instead.', 409);
}
$sentAt = query('SELECT sent_at FROM email_checks WHERE email = ?', [$email])->fetchColumn();
if ($sentAt !== false && strtotime($sentAt) > time() - 60) {
    throw new ApiError('A code was just sent. Wait one minute before asking for another.', 429);
}

$code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);
query('DELETE FROM email_checks WHERE email = ? OR expires_at < ?', [$email, in_minutes(-60)]);
query(
    'INSERT INTO email_checks (email, code_hash, sent_at, expires_at) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE code_hash = VALUES(code_hash), attempts = 0, ticket_hash = NULL,
        sent_at = VALUES(sent_at), expires_at = VALUES(expires_at)',
    [$email, password_hash($code, PASSWORD_DEFAULT), now(), in_minutes(10)]
);

try {
    send_mail(
        $email,
        "$code is your PeerHour code",
        "Your PeerHour verification code is $code.\n\n"
        . "Type it in the app within 10 minutes to finish creating your account.\n"
        . "If you did not ask for it, you can ignore this email."
    );
} catch (Throwable $e) {
    error_log((string) $e);
    query('DELETE FROM email_checks WHERE email = ?', [$email]);
    throw new ApiError('The code could not be sent to this address. Check the address and try again.', 502);
}
success();
