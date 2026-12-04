<?php
declare(strict_types=1);

require_once __DIR__ . '/direct_access_guard.php';

// Checks login status and identifies the current user.
function current_user_id(): ?int
{
    $userId = $_SESSION['user_id'] ?? null;

    if (is_int($userId) && $userId > 0) {
        return $userId;
    }

    if (is_string($userId) && ctype_digit($userId) && (int) $userId > 0) {
        return (int) $userId;
    }

    return null;
}

function is_logged_in(): bool
{
    return current_user_id() !== null;
}

function require_login(): int
{
    $userId = current_user_id();

    if ($userId === null) {
        if (request_wants_json()) {
            respond_with_json(401, [
                'ok' => false,
                'message' => 'Your session has expired. Please log in again.',
            ]);
        }

        set_flash_message('error', 'Please log in to continue.');
        redirect_to('login.php');
    }

    return $userId;
}

function login_user(int $userId, string $passwordHash): void
{
    if ($userId <= 0) {
        throw new InvalidArgumentException('A valid user ID is required.');
    }

    session_regenerate_id(true);
    $_SESSION['user_id'] = $userId;
    $_SESSION['authenticated_at'] = time();
    $_SESSION['password_fingerprint'] = password_fingerprint($passwordHash);
}

/**
 * A short value that changes whenever the user's password changes.
 */
function password_fingerprint(string $passwordHash): string
{
    return hash('sha256', 'cobuild-session|' . $passwordHash);
}

/**
 * Logs the visitor out when their session no longer matches their account.
 *
 * Runs on every request. A session ends if the account was deleted or
 * deactivated, or if the password changed after the session was created
 * (for example through a password reset), so a stolen session stops working
 * once the owner resets their password.
 */
function end_session_if_account_changed(PDO $pdo): void
{
    $userId = current_user_id();

    if ($userId === null) {
        return;
    }

    $statement = $pdo->prepare('SELECT password_hash, is_active FROM users WHERE id = :id');
    $statement->execute(['id' => $userId]);
    $account = $statement->fetch();

    $fingerprint = $_SESSION['password_fingerprint'] ?? '';
    $sessionIsValid = $account !== false
        && (bool) $account['is_active']
        && is_string($fingerprint)
        && hash_equals(password_fingerprint((string) $account['password_hash']), $fingerprint);

    if (!$sessionIsValid) {
        $_SESSION = [];
        session_regenerate_id(true);
    }
}

function logout_user(): void
{
    $_SESSION = [];

    if (ini_get('session.use_cookies')) {
        $cookieParams = session_get_cookie_params();
        setcookie(
            session_name(),
            '',
            time() - 42000,
            $cookieParams['path'],
            $cookieParams['domain'],
            (bool) $cookieParams['secure'],
            (bool) $cookieParams['httponly']
        );
    }

    session_destroy();
}
