<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();

$email = is_string($_POST['email'] ?? null) ? strtolower(trim($_POST['email'])) : '';
$password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';
$passwordConfirmation = is_string($_POST['password_confirmation'] ?? null) ? $_POST['password_confirmation'] : '';

// Limit sign-ups per IP address. This also slows down using the
// "already exists" message below to test which emails are registered.
if (rate_limit_exceeded($pdo, 'register')) {
    set_flash_message('error', 'Too many sign-up attempts from your network. Please wait 15 minutes and try again.');
    redirect_to('register.php');
}

record_rate_limited_attempt($pdo, 'register');

$errors = array_merge(
    validate_required_string($email, 'Email', 255),
    validate_email_address($email),
    validate_password($password)
);

if ($password !== $passwordConfirmation) {
    $errors[] = 'Passwords do not match.';
}

if ($errors !== []) {
    $_SESSION['old_register_email'] = $email;

    foreach ($errors as $error) {
        set_flash_message('error', $error);
    }

    redirect_to('register.php');
}

if (find_user_by_email($pdo, $email) !== null) {
    $_SESSION['old_register_email'] = $email;
    set_flash_message('error', 'An account with this email already exists.');
    redirect_to('register.php');
}

try {
    $passwordHash = password_hash($password, PASSWORD_DEFAULT, PASSWORD_HASH_OPTIONS);
} catch (Throwable $exception) {
    error_log('Password hashing failed: ' . (string) $exception);
    set_flash_message('error', 'Unable to create the account. Please try again.');
    redirect_to('register.php');
}

if ($passwordHash === false) {
    set_flash_message('error', 'Unable to create the account. Please try again.');
    redirect_to('register.php');
}

try {
    create_user($pdo, $email, $passwordHash);
} catch (PDOException $exception) {
    error_log('Registration failed: ' . $exception->getMessage());
    set_flash_message('error', 'Unable to create the account. Please try again.');
    redirect_to('register.php');
}

set_flash_message('success', 'Account created successfully. Please log in.');
redirect_to('login.php');
