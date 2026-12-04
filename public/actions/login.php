<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();

// A bcrypt hash (cost 12, same as stored passwords) of a random value. It is
// checked when the email has no account, so unknown and known emails take the
// same time and response timing does not reveal who is registered.
const LOGIN_TIMING_DUMMY_HASH = '$2y$12$tZXY6UgTgJndLRmyXOmURuvze6p5TwUcDDhHcDpTz4wPCQ/4XEhfq';

$email = is_string($_POST['email'] ?? null) ? strtolower(trim($_POST['email'])) : '';
$password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';

$emailErrors = array_merge(
    validate_required_string($email, 'Email', 255),
    validate_email_address($email)
);

if ($emailErrors !== [] || $password === '') {
    set_flash_message('error', 'Invalid email or password.');
    redirect_to('login.php');
}

if (rate_limit_exceeded($pdo, 'login', $email)) {
    set_flash_message('error', 'Too many failed sign-in attempts. Please wait 15 minutes and try again.');
    redirect_to('login.php');
}

$user = find_user_by_email($pdo, $email);
$storedHash = $user !== null ? (string) $user['password_hash'] : LOGIN_TIMING_DUMMY_HASH;
$passwordMatches = password_verify($password, $storedHash);
$passwordIsValid = $user !== null && $passwordMatches;
$accountIsActive = $user !== null && (bool) $user['is_active'];

if (!$passwordIsValid || !$accountIsActive) {
    record_rate_limited_attempt($pdo, 'login', $email);
    set_flash_message('error', 'Invalid email or password.');
    redirect_to('login.php');
}

clear_rate_limited_attempts($pdo, 'login', $email);

$userId = (int) $user['id'];
login_user($userId, (string) $user['password_hash']);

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
