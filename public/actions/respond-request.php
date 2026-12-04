<?php
declare(strict_types=1);

// Handles accepting, declining, or canceling a connection request.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/connection_repository.php';
require_once __DIR__ . '/../../app/services/connection_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

$userId = require_login();
require_valid_csrf_token();

$requestValue = $_POST['request_id'] ?? '';
$requestId = is_string($requestValue) && ctype_digit($requestValue)
    ? (int) $requestValue
    : 0;
$action = $_POST['action'] ?? '';
// Only known pages are allowed, so the form cannot redirect anywhere else.
$returnPage = ($_POST['return_to'] ?? '') === 'dashboard' ? 'dashboard.php' : 'connections.php';
$statusByAction = [
    'accept' => 'accepted',
    'decline' => 'declined',
    'cancel' => 'canceled',
];

if ($requestId <= 0 || !is_string($action) || !isset($statusByAction[$action])) {
    set_flash_message('error', 'Invalid connection request action.');
    redirect_to($returnPage);
}

try {
    change_connection_request_status($pdo, $requestId, $userId, $statusByAction[$action]);

    $successMessages = [
        'accepted' => 'Connection request accepted.',
        'declined' => 'Connection request declined.',
        'canceled' => 'Connection request canceled.',
    ];
    set_flash_message('success', $successMessages[$statusByAction[$action]]);
} catch (DomainException | InvalidArgumentException $exception) {
    set_flash_message('error', $exception->getMessage());
} catch (PDOException $exception) {
    error_log('Updating connection request failed: ' . $exception->getMessage());
    set_flash_message('error', 'The connection request could not be updated. Please try again.');
}

redirect_to($returnPage);
