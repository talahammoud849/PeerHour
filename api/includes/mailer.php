<?php
/*
 * Sends the verification emails. Two ways are supported, chosen by which
 * environment variables are filled in:
 *   BREVO_API_KEY           sends over HTTPS with the Brevo API
 *   SMTP_USER + SMTP_PASS   sends over SMTP, for example with Gmail
 * MAIL_FROM is the sender address in both cases.
 */
declare(strict_types=1);

const MAIL_SENDER_NAME = 'PeerHour';

function send_mail(string $to, string $subject, string $text): void
{
    $from = getenv('MAIL_FROM') ?: (getenv('SMTP_USER') ?: '');
    if ($from === '') {
        throw new RuntimeException('MAIL_FROM is not set');
    }
    if (getenv('BREVO_API_KEY')) {
        send_with_brevo($from, $to, $subject, $text);
    } elseif (getenv('SMTP_USER') && getenv('SMTP_PASS')) {
        send_with_smtp($from, $to, $subject, $text);
    } else {
        throw new RuntimeException('No way to send email is set up: add BREVO_API_KEY or SMTP_USER and SMTP_PASS');
    }
}

function send_with_brevo(string $from, string $to, string $subject, string $text): void
{
    [$status, $reply] = post_json('https://api.brevo.com/v3/smtp/email', [
        'sender' => ['name' => MAIL_SENDER_NAME, 'email' => $from],
        'to' => [['email' => $to]],
        'subject' => $subject,
        'textContent' => $text,
    ], ['api-key: ' . getenv('BREVO_API_KEY')]);
    if ($status < 200 || $status > 299) {
        throw new RuntimeException("Brevo answered $status: $reply");
    }
}

// Returns [HTTP status, response text].
function post_json(string $url, array $data, array $headers): array
{
    $headers[] = 'Content-Type: application/json';
    $headers[] = 'Accept: application/json';
    $json = json_encode($data, JSON_UNESCAPED_UNICODE);
    if (function_exists('curl_init')) {
        $curl = curl_init($url);
        curl_setopt_array($curl, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $json,
            CURLOPT_HTTPHEADER => $headers,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 12,
        ]);
        $reply = curl_exec($curl);
        if ($reply === false) {
            throw new RuntimeException('Email request failed: ' . curl_error($curl));
        }
        return [(int) curl_getinfo($curl, CURLINFO_RESPONSE_CODE), (string) $reply];
    }
    $reply = file_get_contents($url, false, stream_context_create(['http' => [
        'method' => 'POST',
        'header' => implode("\r\n", $headers),
        'content' => $json,
        'timeout' => 12,
        'ignore_errors' => true,
    ]]));
    if ($reply === false) {
        throw new RuntimeException('Email request failed');
    }
    preg_match('/ (\d{3})/', $http_response_header[0] ?? '', $match);
    return [(int) ($match[1] ?? 0), $reply];
}

function send_with_smtp(string $from, string $to, string $subject, string $text): void
{
    $host = getenv('SMTP_HOST') ?: 'smtp.gmail.com';
    $port = getenv('SMTP_PORT') ?: '465';
    $socket = stream_socket_client("ssl://$host:$port", $code, $error, 12);
    if ($socket === false) {
        throw new RuntimeException("Could not reach $host: $error");
    }
    stream_set_timeout($socket, 12);

    // Sends one line and checks that the server answers with the expected code.
    $say = function (?string $line, int $expected) use ($socket): void {
        if ($line !== null) {
            fwrite($socket, $line . "\r\n");
        }
        do {
            $reply = fgets($socket, 1024);
            if ($reply === false) {
                throw new RuntimeException('The email server stopped answering');
            }
        } while (($reply[3] ?? ' ') === '-'); // more lines follow
        if ((int) substr($reply, 0, 3) !== $expected) {
            throw new RuntimeException('Email server said: ' . trim($reply));
        }
    };

    try {
        $say(null, 220);
        $say('EHLO peerhour', 250);
        $say('AUTH LOGIN', 334);
        $say(base64_encode((string) getenv('SMTP_USER')), 334);
        $say(base64_encode((string) getenv('SMTP_PASS')), 235);
        $say("MAIL FROM:<$from>", 250);
        $say("RCPT TO:<$to>", 250);
        $say('DATA', 354);
        $say(implode("\r\n", [
            'Date: ' . date('r'),
            'From: ' . MAIL_SENDER_NAME . " <$from>",
            "To: <$to>",
            "Subject: $subject",
            'Message-ID: <' . bin2hex(random_bytes(12)) . '@peerhour>',
            'MIME-Version: 1.0',
            'Content-Type: text/plain; charset=utf-8',
            'Content-Transfer-Encoding: base64',
            '',
            rtrim(chunk_split(base64_encode($text))),
            '.',
        ]), 250);
        fwrite($socket, "QUIT\r\n");
    } finally {
        fclose($socket);
    }
}
