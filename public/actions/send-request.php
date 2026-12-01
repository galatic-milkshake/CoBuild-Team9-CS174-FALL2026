<?php
declare(strict_types=1);

// Handles sending a personalized connection request.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/connection_repository.php';
require_once __DIR__ . '/../../app/repositories/message_repository.php';
require_once __DIR__ . '/../../app/services/connection_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

$requesterUserId = require_login();
require_valid_csrf_token();

$recipientValue = $_POST['recipient_id'] ?? '';
$recipientUserId = is_string($recipientValue) && ctype_digit($recipientValue)
    ? (int) $recipientValue
    : 0;
$message = $_POST['message'] ?? '';

if ($recipientUserId <= 0 || $recipientUserId === $requesterUserId || !is_string($message)) {
    set_flash_message('error', 'Please choose a valid user and enter a message.');
    redirect_to('connections.php');
}

try {
    create_or_reopen_connection_request($pdo, $requesterUserId, $recipientUserId, $message);
    set_flash_message('success', 'Your connection request has been sent.');
} catch (DomainException | InvalidArgumentException $exception) {
    set_flash_message('error', $exception->getMessage());
} catch (PDOException $exception) {
    error_log('Sending connection request failed: ' . $exception->getMessage());
    set_flash_message('error', 'The connection request could not be sent. Please try again.');
}

redirect_to('profile.php?id=' . $recipientUserId);
