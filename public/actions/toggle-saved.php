<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/saved_profile_repository.php';
require_once __DIR__ . '/../../app/services/discovery_service.php';

if (!request_method_is('POST')) {
    if (request_wants_json()) {
        respond_with_json(405, ['ok' => false, 'message' => 'Method not allowed.']);
    }

    header('Allow: POST');
    abort_request(405, 'Method not allowed.');
}

$userId = require_discovery_viewer($pdo);
require_valid_csrf_token();

$target = $_POST['target_id'] ?? null;
$targetId = is_string($target) ? filter_var($target, FILTER_VALIDATE_INT, [
    'options' => ['min_range' => 1, 'max_range' => 4294967295],
]) : false;
$action = $_POST['action'] ?? null;

if ($targetId === false || $targetId === $userId || !in_array($action, ['save', 'unsave'], true)) {
    if (request_wants_json()) {
        respond_with_json(422, ['ok' => false, 'message' => 'Choose a valid profile and action.']);
    }

    abort_request(422, 'Choose a valid profile and action.');
}

$returnPath = 'saved.php';
if (($_POST['return_page'] ?? null) === 'connections') {
    $returnPath = 'connections.php#saved-profiles';
} elseif (($_POST['return_page'] ?? null) === 'discover') {
    [$filters, $page] = validate_discovery_filters($_POST, discovery_filter_options($pdo));
    $query = $page === 1 ? $filters : $filters + ['page' => $page];
    [$category, $categoryPage] = validate_discovery_category($_POST);
    if ($category !== null) {
        $query += ['category' => $category] + ($categoryPage > 1 ? ['category_page' => $categoryPage] : []);
    }
    $returnPath = $query === [] ? 'discover.php' : 'discover.php?' . http_build_query($query);
}

if ($action === 'save' && find_profile($pdo, $targetId) === null) {
    if (request_wants_json()) {
        respond_with_json(404, ['ok' => false, 'message' => 'This profile is unavailable.']);
    }

    abort_request(404, 'This profile is unavailable.');
}

try {
    if ($action === 'save') {
        save_discovery_profile($pdo, $userId, $targetId);
        $saved = true;
        $message = 'Profile saved.';
    } else {
        unsave_discovery_profile($pdo, $userId, $targetId);
        $saved = false;
        $message = 'Profile removed from saved profiles.';
    }

    if (request_wants_json()) {
        respond_with_json(200, [
            'ok' => true,
            'saved' => $saved,
            'message' => $message,
        ]);
    }
    set_flash_message('success', $message);
} catch (PDOException $exception) {
    error_log('Saved profile update failed: ' . $exception->getMessage());
    $message = 'Could not update saved profiles. Please try again.';
    if (request_wants_json()) {
        respond_with_json(500, ['ok' => false, 'message' => $message]);
    }
    set_flash_message('error', $message);
}

http_response_code(303);
redirect_to($returnPath);
