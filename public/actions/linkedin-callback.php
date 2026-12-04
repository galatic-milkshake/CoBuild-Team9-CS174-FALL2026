<?php
declare(strict_types=1);

// LinkedIn sends the browser back here after the member signs in (or cancels).
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/user_repository.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';
require_once __DIR__ . '/../../app/services/linkedin_service.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

// The state must match the one this browser was given in linkedin-login.php.
// This stops another site from logging the visitor into someone else's account.
if (!linkedin_state_is_valid($_GET['state'] ?? null)) {
    set_flash_message('error', 'Your LinkedIn sign-in expired or was not started on this site. Please try again.');
    redirect_to('login.php');
}

$linkedinError = $_GET['error'] ?? null;

if ($linkedinError !== null) {
    $cancelled = in_array($linkedinError, ['user_cancelled_login', 'user_cancelled_authorize'], true);
    set_flash_message(
        $cancelled ? 'info' : 'error',
        $cancelled ? 'LinkedIn sign-in was cancelled.' : 'LinkedIn sign-in failed. Please try again.'
    );
    redirect_to('login.php');
}

$code = $_GET['code'] ?? '';

if (!is_string($code) || $code === '' || strlen($code) > 2000) {
    set_flash_message('error', 'LinkedIn sign-in failed. Please try again.');
    redirect_to('login.php');
}

try {
    $member = linkedin_fetch_member($code);
    $result = linkedin_sign_in($pdo, $member);
} catch (DomainException $exception) {
    set_flash_message('error', $exception->getMessage());
    redirect_to('login.php');
} catch (RuntimeException $exception) {
    // Includes PDOException. Never log the code or tokens.
    error_log('LinkedIn sign-in failed: ' . $exception->getMessage());
    set_flash_message('error', 'We could not complete LinkedIn sign-in. Please try again or log in with your password.');
    redirect_to('login.php');
}

$userId = $result['user_id'];
login_user($userId);

try {
    update_last_login($pdo, $userId);
} catch (PDOException $exception) {
    error_log('Updating last login failed: ' . $exception->getMessage());
}

if (find_profile($pdo, $userId) !== null) {
    set_flash_message('success', 'Welcome back.');
    redirect_to('dashboard.php');
}

// No profile yet: pre-fill the edit form with the LinkedIn name and photo.
// Nothing is shown to others until the member saves the form. The login email
// is not copied into the public contact fields; the member decides what to share.
// The photo is imported only once profile photos are set up on this server.
$_SESSION['profile_prefill'] = [
    'display_name' => mb_substr($member['name'], 0, 100),
    'photo_path' => profiles_have_photo_column($pdo) ? linkedin_import_photo($member['picture']) : null,
];

set_flash_message('success', 'Signed in with LinkedIn. Check the details below and finish your profile so other students can find you.');
redirect_to('edit-profile.php');
