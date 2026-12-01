<?php
declare(strict_types=1);

// Handles saving changes to the current user's profile, including the photo.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

// The profile being saved always belongs to the signed-in user.
// Any user ID sent with the form is ignored.
$userId = require_login();

// When an upload is bigger than PHP's post_max_size, PHP throws away the whole
// form, including the CSRF token. Explain that instead of showing a 403.
if ($_POST === [] && $_FILES === [] && (int) ($_SERVER['CONTENT_LENGTH'] ?? 0) > 0) {
    set_flash_message('error', 'The upload was too large. Profile photo must be 2 MB or smaller.');
    redirect_to('edit-profile.php');
}

require_valid_csrf_token();

$result = validate_profile_input($_POST, list_skills($pdo), list_interests($pdo));
$photo = validate_profile_photo_upload($_FILES['photo'] ?? null);
$removePhoto = ($_POST['remove_photo'] ?? '') === '1';

if ($photo['error'] !== null) {
    $result['errors'][] = $photo['error'];
}

if ($result['errors'] !== []) {
    // Keep what the user typed so the form can be shown again with their input.
    // Browsers cannot refill a file field, so ask for the photo again.
    $_SESSION['profile_old_input'] = $result;

    foreach ($result['errors'] as $error) {
        set_flash_message('error', $error);
    }

    if ($photo['tmp_path'] !== null) {
        set_flash_message('info', 'Please choose your photo again after fixing the errors.');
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

if ($photo['tmp_path'] !== null || $removePhoto) {
    $newFilename = null;

    try {
        if ($photo['tmp_path'] !== null) {
            $newFilename = store_profile_photo($photo['tmp_path']);
        }

        delete_profile_photo_file(set_profile_photo($pdo, $userId, $newFilename));
    } catch (RuntimeException | PDOException $exception) {
        error_log('Saving profile photo failed: ' . $exception->getMessage());
        delete_profile_photo_file($newFilename);
        set_flash_message('error', 'Your profile was saved, but the photo could not be updated. Please try again.');
        redirect_to('edit-profile.php');
    }
}

set_flash_message('success', 'Your profile has been saved.');
redirect_to('profile.php');
