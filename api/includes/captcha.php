<?php
/*
 * CAPTCHA made by the server. The app only receives a distorted picture, never
 * the text, so the answer cannot be read from the response. Each picture works
 * for one attempt and expires after five minutes.
 *
 * The PNG is built by hand, so the host does not need the GD extension.
 */
declare(strict_types=1);

const CAPTCHA_LENGTH = 5;
const CAPTCHA_WIDTH = 220;
const CAPTCHA_HEIGHT = 76;

// Every letter is a list of strokes, and every stroke a list of points x, y on
// a grid 4 wide and 6 high. Look-alikes such as O/0 and I/1 are left out.
const CAPTCHA_FONT = [
    'A' => [[0, 6, 2, 0, 4, 6], [0.8, 4, 3.2, 4]],
    'C' => [[4, 1, 3, 0, 1, 0, 0, 1, 0, 5, 1, 6, 3, 6, 4, 5]],
    'E' => [[4, 0, 0, 0, 0, 6, 4, 6], [0, 3, 3, 3]],
    'F' => [[4, 0, 0, 0, 0, 6], [0, 3, 3, 3]],
    'H' => [[0, 0, 0, 6], [4, 0, 4, 6], [0, 3, 4, 3]],
    'J' => [[1.5, 0, 4, 0], [3, 0, 3, 5, 2, 6, 1, 6, 0, 5]],
    'K' => [[0, 0, 0, 6], [4, 0, 0, 3.6], [1.3, 2.5, 4, 6]],
    'L' => [[0, 0, 0, 6, 4, 6]],
    'M' => [[0, 6, 0, 0, 2, 3, 4, 0, 4, 6]],
    'N' => [[0, 6, 0, 0, 4, 6, 4, 0]],
    'P' => [[0, 6, 0, 0, 3, 0, 4, 1, 4, 2, 3, 3, 0, 3]],
    'R' => [[0, 6, 0, 0, 3, 0, 4, 1, 4, 2, 3, 3, 0, 3], [2, 3, 4, 6]],
    'T' => [[0, 0, 4, 0], [2, 0, 2, 6]],
    'W' => [[0, 0, 1, 6, 2, 2.5, 3, 6, 4, 0]],
    'X' => [[0, 0, 4, 6], [4, 0, 0, 6]],
    'Y' => [[0, 0, 2, 3, 4, 0], [2, 3, 2, 6]],
    '3' => [[0, 0, 4, 0, 2, 2.4, 3.4, 2.8, 4, 4, 3.4, 5.6, 2, 6, 0, 5.2]],
    '4' => [[3, 6, 3, 0, 0, 4, 4, 4]],
    '7' => [[0, 0, 4, 0, 1.5, 6]],
    '9' => [[4, 1.6, 3.4, 3, 1, 3.2, 0, 2.2, 0, 1, 1, 0, 3, 0, 4, 1, 4, 3.4, 3, 6, 1.4, 6]],
];

function captcha_hash(string $id, string $answer): string
{
    return hash('sha256', $id . '|' . strtoupper(trim($answer)));
}

function new_captcha(): array
{
    $answer = '';
    $letters = array_map('strval', array_keys(CAPTCHA_FONT));
    for ($i = 0; $i < CAPTCHA_LENGTH; $i++) {
        $answer .= $letters[random_int(0, count($letters) - 1)];
    }
    $id = bin2hex(random_bytes(16));
    query('DELETE FROM captchas WHERE expires_at <= ?', [now()]);
    query(
        'INSERT INTO captchas (captcha_id, answer_hash, expires_at) VALUES (?, ?, ?)',
        [$id, captcha_hash($id, $answer), in_minutes(5)]
    );
    return ['captcha_id' => $id, 'image' => base64_encode(captcha_png($answer))];
}

// Checks the answer sent with a form. The picture is deleted either way.
function require_captcha(): void
{
    $id = body()['captcha_id'] ?? '';
    $answer = body()['captcha_text'] ?? '';
    if (!is_string($id) || !is_string($answer) || trim($answer) === '') {
        throw new ApiError('Type the characters shown in the picture.');
    }
    $hash = query(
        'SELECT answer_hash FROM captchas WHERE captcha_id = ? AND expires_at > ?',
        [$id, now()]
    )->fetchColumn();
    // rowCount tells which request used the picture if two arrive together
    $used = query('DELETE FROM captchas WHERE captcha_id = ?', [$id])->rowCount() === 1;
    if ($hash === false || !$used || !hash_equals($hash, captcha_hash($id, $answer))) {
        throw new ApiError('Those characters do not match the picture. Try the new one.');
    }
}

// Draws a thick line with soft edges by moving a round dot along it.
function captcha_line(array &$pixels, array $from, array $to, int $shade): void
{
    $steps = (int) ceil(hypot($to[0] - $from[0], $to[1] - $from[1])) + 1;
    for ($i = 0; $i <= $steps; $i++) {
        $x = $from[0] + ($to[0] - $from[0]) * $i / $steps;
        $y = $from[1] + ($to[1] - $from[1]) * $i / $steps;
        for ($py = (int) $y - 3; $py <= $y + 3; $py++) {
            for ($px = (int) $x - 3; $px <= $x + 3; $px++) {
                if (isset($pixels[$py][$px])) {
                    $edge = max(0, min(1, hypot($px - $x, $py - $y) - 1.6));
                    $pixels[$py][$px] = min($pixels[$py][$px], (int) ($shade + $edge * (255 - $shade)));
                }
            }
        }
    }
}

function captcha_png(string $answer): string
{
    // light, slightly uneven background
    $pixels = [];
    for ($y = 0; $y < CAPTCHA_HEIGHT; $y++) {
        for ($x = 0; $x < CAPTCHA_WIDTH; $x++) {
            $pixels[$y][$x] = 255 - random_int(0, 26);
        }
    }

    foreach (str_split($answer) as $i => $letter) {
        $angle = random_int(-20, 20) * M_PI / 180;
        $slant = random_int(-20, 20) / 100;
        $size = random_int(66, 76) / 10; // pixels per grid step
        $centerX = 27 + $i * 41 + random_int(-3, 3);
        $centerY = CAPTCHA_HEIGHT / 2 + random_int(-6, 6);
        $shade = random_int(20, 85);
        foreach (CAPTCHA_FONT[$letter] as $stroke) {
            // move the points to their place in the picture, then join them
            $points = [];
            foreach (array_chunk($stroke, 2) as [$x, $y]) {
                $u = ($x - 2) * $size * 0.95 + $slant * ($y - 3) * $size;
                $v = ($y - 3) * $size;
                $points[] = [
                    $centerX + $u * cos($angle) - $v * sin($angle),
                    $centerY + $u * sin($angle) + $v * cos($angle),
                ];
            }
            for ($p = 1; $p < count($points); $p++) {
                captcha_line($pixels, $points[$p - 1], $points[$p], $shade);
            }
        }
    }

    // three wavy lines across the letters
    for ($line = 0; $line < 3; $line++) {
        $base = random_int(14, CAPTCHA_HEIGHT - 14);
        $height = random_int(5, 14);
        $length = random_int(18, 40);
        $phase = random_int(0, 628) / 100;
        for ($x = 0; $x < CAPTCHA_WIDTH; $x++) {
            $y = (int) ($base + $height * sin($x / $length + $phase));
            for ($t = 0; $t < 2; $t++) {
                if ($y + $t >= 0 && $y + $t < CAPTCHA_HEIGHT) {
                    $pixels[$y + $t][$x] = min($pixels[$y + $t][$x], 120);
                }
            }
        }
    }

    // PNG file: signature, then size, grey pixel data and end marker
    $raw = '';
    foreach ($pixels as $row) {
        $raw .= "\0" . pack('C*', ...$row);
    }
    $chunk = fn (string $type, string $data) =>
        pack('N', strlen($data)) . $type . $data . pack('N', crc32($type . $data));
    return "\x89PNG\r\n\x1a\n"
        . $chunk('IHDR', pack('NNCCCCC', CAPTCHA_WIDTH, CAPTCHA_HEIGHT, 8, 0, 0, 0, 0))
        . $chunk('IDAT', gzcompress($raw))
        . $chunk('IEND', '');
}
