<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/password_reset_repository.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';
require_once __DIR__ . '/../../app/services/password_reset_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();

$token = is_string($_POST['token'] ?? null) ? $_POST['token'] : '';
$password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';
$confirmation = is_string($_POST['password_confirmation'] ?? null)
    ? $_POST['password_confirmation']
    : '';
$errors = validate_password($password);
if ($password !== $confirmation) {
    $errors[] = 'Passwords do not match.';
}

if ($token === '') {
    $errors[] = 'This reset link is invalid or has expired.';
}

if ($errors !== []) {
    foreach ($errors as $error) {
        set_flash_message('error', $error);
    }
    redirect_to($token === '' ? 'forgot-password.php' : 'reset-password.php?token=' . rawurlencode($token));
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT, PASSWORD_HASH_OPTIONS);
if ($passwordHash === false) {
    set_flash_message('error', 'Could not reset your password. Please try again.');
    redirect_to('forgot-password.php');
}

try {
    $pdo->beginTransaction();
    $reset = find_valid_password_reset_token($pdo, $token, true);
    if ($reset === null) {
        $pdo->rollBack();
        set_flash_message('error', 'This reset link is invalid or has expired.');
        redirect_to('forgot-password.php');
    }

    update_user_password($pdo, $reset['user_id'], $passwordHash);
    mark_password_reset_token_used($pdo, $reset['id']);
    $pdo->commit();
} catch (Throwable $exception) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log('Password reset failed: ' . $exception->getMessage());
    set_flash_message('error', 'Could not reset your password. Please try again.');
    redirect_to('forgot-password.php');
}

set_flash_message('success', 'Your password has been reset. You can now log in.');
redirect_to('login.php');
