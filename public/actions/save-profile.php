<?php
declare(strict_types=1);

// Handles saving changes to the current user's profile.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

// The profile being saved always belongs to the signed-in user.
// Any user ID sent with the form is ignored.
$userId = require_login();
require_valid_csrf_token();

$result = validate_profile_input($_POST, list_skills($pdo), list_interests($pdo));

if ($result['errors'] !== []) {
    // Keep what the user typed so the form can be shown again with their input.
    $_SESSION['profile_old_input'] = $result;

    foreach ($result['errors'] as $error) {
        set_flash_message('error', $error);
    }

    redirect_to('edit-profile.php');
}

try {
    save_profile(
        $pdo,
        $userId,
        $result['data'],
        $result['offered_skill_ids'],
        $result['wanted_skill_ids'],
        $result['interest_ids']
    );
} catch (PDOException $exception) {
    error_log('Saving profile failed: ' . $exception->getMessage());
    $_SESSION['profile_old_input'] = $result;
    set_flash_message('error', 'Your profile could not be saved. Please try again.');
    redirect_to('edit-profile.php');
}

set_flash_message('success', 'Your profile has been saved.');
redirect_to('profile.php');
