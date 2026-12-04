<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/../repositories/password_reset_repository.php';

const PASSWORD_RESET_GENERIC_MESSAGE =
    'If an active account matches that email, we sent a password reset link. Please check your inbox.';

function generate_password_reset_token(): string
{
    return rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
}

function send_password_reset_email(array $config, string $email, string $resetUrl): bool
{
    $subject = 'Reset your CoBuild password';
    $body = "We received a request to reset your CoBuild password.\n\n"
        . "Use this link within the next hour:\n"
        . $resetUrl . "\n\n"
        . "If you did not request this, you can ignore this email. Your password will not change.\n";

    $mailFrom = (string) ($config['app']['mail_from'] ?? 'noreply@localhost');
    if (filter_var($mailFrom, FILTER_VALIDATE_EMAIL) === false) {
        $mailFrom = 'noreply@localhost';
    }

    $headers = implode("\r\n", [
        'From: ' . $mailFrom,
        'Content-Type: text/plain; charset=UTF-8',
    ]);

    if (!function_exists('mail')) {
        return false;
    }

    return mail($email, $subject, $body, $headers);
}
