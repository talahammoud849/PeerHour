<?php
/*
 * Loaded first by every API page. It connects to the online MySQL database,
 * reads the JSON object sent by the app and holds the small helper functions
 * that the pages share.
 */
declare(strict_types=1);

const SESSION_HOURS = 24;
const REMINDER_MINUTES = 60;

// Hosts without environment variables can use includes/config.local.php instead
// (copy config.example.php). That file is ignored by git.
if (is_file(__DIR__ . '/config.local.php')) {
    foreach (require __DIR__ . '/config.local.php' as $name => $value) {
        putenv("$name=$value");
    }
}

ini_set('display_errors', '0');
date_default_timezone_set(getenv('APP_TIMEZONE') ?: 'Asia/Beirut');

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

class ApiError extends Exception
{
    public function __construct(string $message, public int $status = 422)
    {
        parent::__construct($message);
    }
}

// Any problem ends here, so the app always gets a JSON object back.
set_exception_handler(function (Throwable $e): void {
    if ($e instanceof ApiError) {
        send_json(['ok' => false, 'error' => $e->getMessage()], $e->status);
    }
    error_log((string) $e); // details stay on the server
    send_json(['ok' => false, 'error' => 'The server could not finish this request. Try again.'], 500);
});

function send_json(array $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function success(array $data = []): never
{
    send_json(['ok' => true] + $data);
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf(
            'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            getenv('DB_HOST'), getenv('DB_PORT') ?: '3306', getenv('DB_NAME')
        );
        $pdo = new PDO($dsn, getenv('DB_USERNAME') ?: '', getenv('DB_PASSWORD') ?: '', [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
        // Each query sees the newest committed bookings, even inside a transaction.
        $pdo->exec('SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED');
    }
    return $pdo;
}

// Runs a prepared statement. Values are never pasted into the SQL text.
function query(string $sql, array $params = []): PDOStatement
{
    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

// Runs $work as one unit: either everything in it is saved or nothing is.
function transaction(callable $work): mixed
{
    db()->beginTransaction();
    try {
        $result = $work();
        db()->commit();
        return $result;
    } catch (Throwable $e) {
        if (db()->inTransaction()) {
            db()->rollBack();
        }
        throw $e;
    }
}

function now(): string
{
    return date('Y-m-d H:i:s');
}

function in_minutes(int $minutes): string
{
    return date('Y-m-d H:i:s', time() + $minutes * 60);
}

// The JSON object posted by the app.
function body(): array
{
    static $body = null;
    if ($body === null) {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            throw new ApiError('Send this request with POST.', 405);
        }
        $body = json_decode(file_get_contents('php://input') ?: '{}', true);
        if (!is_array($body)) {
            throw new ApiError('The request is not valid JSON.', 400);
        }
    }
    return $body;
}

function text(string $field, string $label, int $min, int $max): string
{
    $value = body()[$field] ?? '';
    $value = is_string($value) ? trim($value) : '';
    // counts characters, not bytes, so Arabic names get the full length
    $length = preg_match_all('/./us', $value);
    if ($length === false || $length < $min) {
        throw new ApiError($min <= 1 ? "Enter $label." : ucfirst($label) . " needs at least $min characters.");
    }
    if ($length > $max) {
        throw new ApiError(ucfirst($label) . " can have at most $max characters.");
    }
    return $value;
}

// A whole number above zero, or null when the field was left out.
function optional_id(string $field): ?int
{
    $value = body()[$field] ?? null;
    if ($value === null || $value === '') {
        return null;
    }
    $id = filter_var($value, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    if ($id === false) {
        throw new ApiError("The value of $field is not valid.", 400);
    }
    return $id;
}

function required_id(string $field, string $label): int
{
    return optional_id($field) ?? throw new ApiError("Choose $label.");
}

// Reads a date/time written in $format and rejects impossible ones such as 31 February.
function parse_date(mixed $value, string $format): ?DateTimeImmutable
{
    if (!is_string($value)) {
        return null;
    }
    $date = DateTimeImmutable::createFromFormat('!' . $format, $value);
    return $date !== false && $date->format($format) === $value ? $date : null;
}

function email_field(): string
{
    $email = body()['email'] ?? '';
    $email = is_string($email) ? strtolower(trim($email)) : '';
    if (strlen($email) > 190 || filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        throw new ApiError('Enter a valid email address, such as name@example.com.');
    }
    return $email;
}

/* ---- sessions ---- */

function public_user(int $userId): array
{
    $user = query(
        'SELECT u.user_id, u.full_name, u.email, u.role, t.user_id IS NOT NULL AS is_tutor
           FROM users u LEFT JOIN tutors t ON t.user_id = u.user_id
          WHERE u.user_id = ?',
        [$userId]
    )->fetch();
    $user['is_tutor'] = (bool) $user['is_tutor'];
    return $user;
}

// Creates a session that lasts 24 hours and returns its token.
function start_session(int $userId): string
{
    query('DELETE FROM sessions WHERE expires_at <= ?', [now()]);
    $token = bin2hex(random_bytes(32));
    query(
        'INSERT INTO sessions (token_hash, user_id, expires_at) VALUES (?, ?, ?)',
        [hash('sha256', $token), $userId, in_minutes(SESSION_HOURS * 60)]
    );
    return $token;
}

function token_hash(): string
{
    $token = body()['token'] ?? '';
    return hash('sha256', is_string($token) ? $token : '');
}

// Stops the request unless the token belongs to a session that is still valid.
function require_login(): array
{
    $userId = query(
        'SELECT user_id FROM sessions WHERE token_hash = ? AND expires_at > ?',
        [token_hash(), now()]
    )->fetchColumn();
    if ($userId === false) {
        throw new ApiError('Your session has ended. Log in again.', 401);
    }
    return public_user((int) $userId);
}

function require_student(): array
{
    $user = require_login();
    if ($user['role'] !== 'student') {
        throw new ApiError('Only students can do this.', 403);
    }
    return $user;
}

function require_tutor(): array
{
    $user = require_student();
    if (!$user['is_tutor']) {
        throw new ApiError('Register as a peer tutor first.', 403);
    }
    return $user;
}

function require_admin(): array
{
    $user = require_login();
    if ($user['role'] !== 'admin') {
        throw new ApiError('Only an admin can see this.', 403);
    }
    return $user;
}
