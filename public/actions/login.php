<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();

$email = strtolower(trim((string) ($_POST['email'] ?? '')));
$password = (string) ($_POST['password'] ?? '');

$emailErrors = array_merge(
    validate_required_string($email, 'Email', 255),
    validate_email_address($email)
);

if ($emailErrors !== [] || $password === '') {
    set_flash_message('error', 'Invalid email or password.');
    redirect_to('login.php');
}

$user = find_user_by_email($pdo, $email);
$passwordIsValid = $user !== null
    && password_verify($password, (string) $user['password_hash']);
$accountIsActive = $user !== null && (bool) $user['is_active'];

if (!$passwordIsValid || !$accountIsActive) {
    set_flash_message('error', 'Invalid email or password.');
    redirect_to('login.php');
}

$userId = (int) $user['id'];
login_user($userId);

try {
    update_last_login($pdo, $userId);
} catch (PDOException $exception) {
    error_log('Updating last login failed: ' . $exception->getMessage());
}

if (find_profile($pdo, $userId) === null) {
    set_flash_message('info', 'Please complete your profile to continue.');
    redirect_to('edit-profile.php');
}

set_flash_message('success', 'Welcome back.');
redirect_to('dashboard.php');
