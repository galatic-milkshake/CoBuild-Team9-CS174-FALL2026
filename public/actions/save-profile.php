<?php
declare(strict_types=1);

// Handles saving changes to the current user's profile.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';
require_once __DIR__ . '/../../app/services/profile_photo_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

// The profile being saved always belongs to the signed-in user.
// Any user ID sent with the form is ignored.
$userId = require_login();
require_valid_csrf_token();

$profileInput = $_POST;
$existingProfile = find_profile($pdo, $userId);
foreach (['collaboration_type', 'time_commitment', 'availability', 'work_mode', 'working_preferences'] as $field) {
    if (!array_key_exists($field, $profileInput)) {
        $profileInput[$field] = $existingProfile[$field] ?? '';
    }
}
$existingSkills = find_profile_skills($pdo, $userId);
$profileInput['offered_skills'] = array_map('strval', array_keys($existingSkills['offered']));
$profileInput['wanted_skills'] = array_map('strval', array_keys($existingSkills['wanted']));
$profileInput['interests'] = array_map('strval', array_keys(find_profile_interests($pdo, $userId)));

$result = validate_profile_input($profileInput, list_skills($pdo), list_interests($pdo));

if ($result['errors'] !== []) {
    // Keep what the user typed so the form can be shown again with their input.
    $_SESSION['profile_old_input'] = $result;

    foreach ($result['errors'] as $error) {
        set_flash_message('error', $error);
    }

    redirect_to('edit-profile.php');
}

// Check and store a new photo before saving, so a bad image keeps the form as typed.
$photoUpload = $_FILES['photo'] ?? null;
$newPhotoPath = null;
if (profile_photo_was_submitted($photoUpload) && profiles_have_photo_column($pdo)) {
    try {
        $newPhotoPath = store_profile_photo($photoUpload);
    } catch (DomainException $exception) {
        $_SESSION['profile_old_input'] = $result;
        set_flash_message('error', $exception->getMessage());
        redirect_to('edit-profile.php');
    }
}
$removePhoto = $newPhotoPath === null
    && ($_POST['remove_photo'] ?? '') === '1'
    && profiles_have_photo_column($pdo);

try {
    save_profile(
        $pdo,
        $userId,
        $result['data'],
        $result['offered_skill_ids'],
        $result['wanted_skill_ids'],
        $result['interest_ids'],
        $result['interest_cards']
    );
} catch (PDOException $exception) {
    error_log('Saving profile failed: ' . $exception->getMessage());
    delete_profile_photo_file($newPhotoPath);
    $_SESSION['profile_old_input'] = $result;
    set_flash_message('error', 'Your profile could not be saved. Please try again.');
    redirect_to('edit-profile.php');
}

// A photo imported by "Continue with LinkedIn", waiting for the first save.
// It is used unless the member uploads another one or ticks Remove photo.
$linkedinPhotoPath = $_SESSION['profile_prefill']['photo_path'] ?? null;
unset($_SESSION['profile_prefill']);
if (!is_profile_photo_path($linkedinPhotoPath) || !profiles_have_photo_column($pdo)) {
    $linkedinPhotoPath = null;
}
$removePhoto = $removePhoto || (($_POST['remove_photo'] ?? '') === '1' && $linkedinPhotoPath !== null);

if ($newPhotoPath !== null || $removePhoto || $linkedinPhotoPath !== null) {
    $finalPhotoPath = $newPhotoPath ?? ($removePhoto ? null : $linkedinPhotoPath);
    try {
        $previousPhotoPath = update_profile_photo($pdo, $userId, $finalPhotoPath);
        if ($previousPhotoPath !== $finalPhotoPath) {
            delete_profile_photo_file($previousPhotoPath);
        }
        if ($linkedinPhotoPath !== $finalPhotoPath) {
            delete_profile_photo_file($linkedinPhotoPath);
        }
    } catch (PDOException | DomainException $exception) {
        error_log('Saving profile photo failed: ' . $exception->getMessage());
        delete_profile_photo_file($newPhotoPath);
        set_flash_message('error', 'Your profile was saved, but the photo could not be updated. Please try again.');
        redirect_to('profile.php');
    }
}

set_flash_message('success', 'Your profile has been saved.');
redirect_to('profile.php');
