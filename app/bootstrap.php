<?php
declare(strict_types=1);

require_once __DIR__ . '/core/direct_access_guard.php';

// Loads local configuration and initializes shared application dependencies.
ini_set('display_errors', '0');
ini_set('display_startup_errors', '0');

try {
    $configPath = __DIR__ . '/config/config.local.php';

    if (!is_file($configPath)) {
        throw new RuntimeException(
            'Missing local configuration. Copy config.example.php to config.local.php before running the application.'
        );
    }

    $config = require $configPath;

    if (!is_array($config) || !isset($config['database'], $config['app'])) {
        throw new RuntimeException('Application configuration is incomplete.');
    }

    $sessionName = (string) ($config['app']['session_name'] ?? 'cobuild_session');
    $secureCookies = (bool) ($config['app']['secure_cookies'] ?? false);
    $httpsHeader = strtolower((string) ($_SERVER['HTTPS'] ?? ''));
    $requestScheme = strtolower((string) ($_SERVER['REQUEST_SCHEME'] ?? ''));
    $forwardedProto = strtolower(trim(explode(',', (string) ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? ''), 2)[0]));
    $isHttpsRequest = in_array($httpsHeader, ['on', '1'], true)
        || $requestScheme === 'https'
        || (string) ($_SERVER['SERVER_PORT'] ?? '') === '443'
        || $forwardedProto === 'https';

    // A Secure cookie is ignored by browsers on HTTP, which makes every POST
    // appear logged out during local or non-TLS server testing.
    $secureCookies = $secureCookies && $isHttpsRequest;

    if (session_status() === PHP_SESSION_NONE) {
        session_name($sessionName);
        session_set_cookie_params([
            'lifetime' => 0,
            'path' => '/',
            'secure' => $secureCookies,
            'httponly' => true,
            'samesite' => 'Lax',
        ]);
        session_start();
    }

    require_once __DIR__ . '/core/helpers.php';
    require_once __DIR__ . '/core/database.php';
    require_once __DIR__ . '/core/auth.php';
    require_once __DIR__ . '/core/csrf.php';
    require_once __DIR__ . '/core/validation.php';

    $pdo = create_pdo($config['database']);
} catch (Throwable $exception) {
    error_log('Application bootstrap failed: ' . (string) $exception);
    http_response_code(500);
    header('Content-Type: text/plain; charset=UTF-8');
    echo 'Service unavailable';
    exit;
}
