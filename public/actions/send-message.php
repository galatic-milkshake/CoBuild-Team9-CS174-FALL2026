<?php
declare(strict_types=1);

// Handles sending a message within an authorized conversation.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/connection_repository.php';
require_once __DIR__ . '/../../app/repositories/message_repository.php';
require_once __DIR__ . '/../../app/services/connection_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

$userId = require_login();
require_valid_csrf_token();

$conversationValue = $_POST['conversation_id'] ?? '';
$conversationId = is_string($conversationValue) && ctype_digit($conversationValue)
    ? (int) $conversationValue
    : 0;
$body = $_POST['body'] ?? '';

if ($conversationId <= 0 || !is_string($body)) {
    set_flash_message('error', 'Please enter a valid message.');
    redirect_to('connections.php');
}

$conversation = find_conversation_for_user($pdo, $conversationId, $userId);

if ($conversation === null || !are_connected($pdo, $userId, (int) $conversation['other_user_id'])) {
    http_response_code(404);
    abort_request(404, 'Conversation not found.');
}

$errors = validate_message_body($body);

if ($errors !== []) {
    set_flash_message('error', $errors[0]);
    redirect_to('conversation.php?id=' . $conversationId);
}

try {
    insert_message($pdo, $conversationId, $userId, trim($body));
    set_flash_message('success', 'Message sent.');
} catch (PDOException $exception) {
    error_log('Sending message failed: ' . $exception->getMessage());
    set_flash_message('error', 'The message could not be sent. Please try again.');
}

redirect_to('conversation.php?id=' . $conversationId);
