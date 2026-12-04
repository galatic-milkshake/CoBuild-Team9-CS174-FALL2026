<?php
declare(strict_types=1);

// Puts a saved profile into a group: an existing one, or a new one the user names.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/saved_profile_repository.php';
require_once __DIR__ . '/../../app/services/discovery_service.php';
require_once __DIR__ . '/../../app/services/profile_service.php';

if (!request_method_is('POST')) {
    header('Allow: POST');
    abort_request(405, 'Method not allowed.');
}

$userId = require_discovery_viewer($pdo);
require_valid_csrf_token();

$returnPath = ($_POST['return_page'] ?? null) === 'saved' ? 'saved.php' : 'connections.php#saved-profiles';

$target = $_POST['target_id'] ?? null;
$targetId = is_string($target) ? filter_var($target, FILTER_VALIDATE_INT, [
    'options' => ['min_range' => 1, 'max_range' => 4294967295],
]) : false;
if ($targetId === false) {
    abort_request(422, 'Choose a valid saved profile.');
}

if (!saved_profile_groups_available($pdo)) {
    set_flash_message('error', 'Saved profile groups are not available yet.');
    redirect_to($returnPath);
}

// A typed new group name wins over the dropdown, which must name an existing group.
$newGroup = is_string($_POST['new_group'] ?? null) ? trim($_POST['new_group']) : '';
$chosen = is_string($_POST['saved_for'] ?? null) ? trim($_POST['saved_for']) : '';
if ($newGroup === '' && $chosen !== '' && !in_array($chosen, saved_group_choices($pdo, $userId), true)) {
    $chosen = '';
}

[$labels, $groupError] = clean_saved_group_labels([$newGroup !== '' ? $newGroup : $chosen]);
if ($groupError !== null || $labels === []) {
    set_flash_message('error', $groupError ?? 'Choose a group, or type a name for a new one.');
    redirect_to($returnPath);
}
$label = $labels[0];

try {
    if (!add_saved_profile_groups($pdo, $userId, $targetId, [$label])) {
        set_flash_message('error', 'That profile is not in your saved profiles.');
        redirect_to($returnPath);
    }
} catch (PDOException $exception) {
    error_log('Moving a saved profile failed: ' . $exception->getMessage());
    set_flash_message('error', 'Could not move that profile. Please try again.');
    redirect_to($returnPath);
}

set_flash_message('success', 'Moved to “' . $label . '”.');
redirect_to($returnPath);
