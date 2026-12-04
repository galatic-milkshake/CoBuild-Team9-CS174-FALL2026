<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';
require_once __DIR__ . '/../../app/services/password_reset_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();

$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$emailIsValid = validate_email_address($email) === [];

if ($emailIsValid) {
    $user = find_user_by_email($pdo, $email);
    if ($user !== null && (bool) $user['is_active']) {
        try {
            $token = generate_password_reset_token();
            $pdo->beginTransaction();
            invalidate_password_reset_tokens($pdo, (int) $user['id']);
            create_password_reset_token($pdo, (int) $user['id'], hash('sha256', $token));
            $pdo->commit();

            $resetPath = app_url('reset-password.php?token=' . rawurlencode($token));
            $publicOrigin = rtrim(
                (string) ($config['app']['public_origin'] ?? 'https://robertnicholson.info'),
                '/'
            );
            $resetUrl = preg_match('/\Ahttps?:\/\//i', $resetPath) === 1
                ? $resetPath
                : $publicOrigin . '/' . ltrim($resetPath, '/');
            if (!send_password_reset_email($config, (string) $user['email'], $resetUrl)) {
                error_log('Password reset email could not be sent.');
            }
        } catch (Throwable $exception) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            error_log('Password reset request failed: ' . $exception->getMessage());
        }
    }
}

// Keep this response identical for unknown and known email addresses.
set_flash_message('info', PASSWORD_RESET_GENERIC_MESSAGE);
redirect_to('forgot-password.php');
