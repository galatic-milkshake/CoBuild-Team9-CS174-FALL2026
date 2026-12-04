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

    // The class server hosts every team's app on one domain. Limit the session
    // cookie to this app's folder so browsers do not send it to other apps.
    $basePath = (string) (parse_url((string) ($config['app']['base_url'] ?? ''), PHP_URL_PATH) ?? '');
    $cookiePath = '/' . trim($basePath, '/');
    $cookiePath = $cookiePath === '/' ? '/' : $cookiePath . '/';

    // Security headers for every response:
    // - CSP: scripts only from this site, no plugins, no framing (clickjacking),
    //   forms only post back to this site. Inline styles stay allowed for one
    //   progress bar; fonts come from Google Fonts.
    // - nosniff: browsers must not guess file types.
    // - Referrer-Policy: password reset tokens in URLs never leave this site.
    header_remove('X-Powered-By');
    header(
        "Content-Security-Policy: default-src 'self'; script-src 'self'; "
        . "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; "
        . "img-src 'self' data:; connect-src 'self'; object-src 'none'; base-uri 'self'; "
        . "form-action 'self'; frame-ancestors 'none'"
    );
    header('X-Frame-Options: DENY');
    header('X-Content-Type-Options: nosniff');
    header('Referrer-Policy: same-origin');

    if (session_status() === PHP_SESSION_NONE) {
        session_name($sessionName);
        session_set_cookie_params([
            'lifetime' => 0,
            'path' => $cookiePath,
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
    require_once __DIR__ . '/core/rate_limit.php';

    $pdo = create_pdo($config['database']);
    end_session_if_account_changed($pdo);
} catch (Throwable $exception) {
    error_log('Application bootstrap failed: ' . (string) $exception);
    http_response_code(500);
    header('Content-Type: text/plain; charset=UTF-8');
    echo 'Service unavailable';
    exit;
}
