<?php
/*
 * Only for hosts that do not offer environment variables.
 * Copy this file to config.local.php and fill it in. Never commit the copy.
 */
return [
    'DB_HOST' => '',
    'DB_PORT' => '3306',
    'DB_NAME' => '',
    'DB_USERNAME' => '',
    'DB_PASSWORD' => '',

    // The address that verification codes are sent from.
    'MAIL_FROM' => '',

    // Fill in ONE of the two ways to send email.
    // 1) Brevo, over HTTPS
    'BREVO_API_KEY' => '',
    // 2) SMTP, for example Gmail with an app password
    'SMTP_HOST' => 'smtp.gmail.com',
    'SMTP_USER' => '',
    'SMTP_PASS' => '',

    'APP_TIMEZONE' => 'Asia/Beirut',
];
