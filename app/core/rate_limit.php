<?php
declare(strict_types=1);

// Slows down password guessing and bulk account probing.
//
// Each attempt is stored in `security_attempts` under an action name ("login",
// "register", "password_reset") and a key, such as an email address or an IP
// address. Keys are stored only as SHA-256 hashes, so the table never holds raw
// email or IP addresses.
//
// If the table does not exist yet (code uploaded before its migration), the
// checks log the error and allow the request, so sign-in keeps working.

const RATE_LIMIT_WINDOW_SECONDS = 900;

/** Limits per action: [maximum attempts per key, maximum attempts per IP], within the window. */
const RATE_LIMITS = [
    'login' => [5, 30],
    'register' => [null, 10],
    'password_reset' => [3, 10],
];

function client_ip_address(): string
{
    // REMOTE_ADDR is set by the web server. Forwarded headers are ignored
    // because any visitor can send them.
    return (string) ($_SERVER['REMOTE_ADDR'] ?? 'unknown');
}

function rate_limit_key_hash(string $action, string $key): string
{
    return hash('sha256', $action . '|' . strtolower(trim($key)));
}

/**
 * Returns true when the action is currently blocked for this key or this IP.
 */
function rate_limit_exceeded(PDO $pdo, string $action, ?string $key = null): bool
{
    [$perKey, $perIp] = RATE_LIMITS[$action];

    try {
        $count = $pdo->prepare(
            'SELECT COUNT(*) FROM security_attempts
             WHERE action = :action
               AND key_hash = :key_hash
               AND attempted_at > DATE_SUB(CURRENT_TIMESTAMP, INTERVAL ' . RATE_LIMIT_WINDOW_SECONDS . ' SECOND)'
        );

        if ($perKey !== null && $key !== null && $key !== '') {
            $count->execute(['action' => $action, 'key_hash' => rate_limit_key_hash($action, 'key:' . $key)]);
            if ((int) $count->fetchColumn() >= $perKey) {
                return true;
            }
        }

        $count->execute(['action' => $action, 'key_hash' => rate_limit_key_hash($action, 'ip:' . client_ip_address())]);

        return (int) $count->fetchColumn() >= $perIp;
    } catch (PDOException $exception) {
        error_log('Rate limit check failed (is the security_attempts migration applied?): ' . $exception->getMessage());

        return false;
    }
}

/**
 * Records one attempt for the key (if given) and for the client IP.
 */
function record_rate_limited_attempt(PDO $pdo, string $action, ?string $key = null): void
{
    try {
        $insert = $pdo->prepare(
            'INSERT INTO security_attempts (action, key_hash) VALUES (:action, :key_hash)'
        );

        if ($key !== null && $key !== '') {
            $insert->execute(['action' => $action, 'key_hash' => rate_limit_key_hash($action, 'key:' . $key)]);
        }

        $insert->execute(['action' => $action, 'key_hash' => rate_limit_key_hash($action, 'ip:' . client_ip_address())]);

        // Keep the table small: old rows no longer affect any limit.
        if (random_int(1, 50) === 1) {
            $pdo->exec('DELETE FROM security_attempts WHERE attempted_at < DATE_SUB(CURRENT_TIMESTAMP, INTERVAL 1 DAY)');
        }
    } catch (PDOException $exception) {
        error_log('Recording a rate-limited attempt failed: ' . $exception->getMessage());
    }
}

/**
 * Forgets the failed attempts for a key, for example after a successful login.
 */
function clear_rate_limited_attempts(PDO $pdo, string $action, string $key): void
{
    try {
        $delete = $pdo->prepare('DELETE FROM security_attempts WHERE action = :action AND key_hash = :key_hash');
        $delete->execute(['action' => $action, 'key_hash' => rate_limit_key_hash($action, 'key:' . $key)]);
    } catch (PDOException $exception) {
        error_log('Clearing rate-limited attempts failed: ' . $exception->getMessage());
    }
}
