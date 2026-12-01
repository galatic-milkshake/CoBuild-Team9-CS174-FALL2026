<?php
declare(strict_types=1);

// Returns authorized conversation messages as JSON.
require_once __DIR__ . '/../../../app/bootstrap.php';
require_once __DIR__ . '/../../../app/repositories/connection_repository.php';
require_once __DIR__ . '/../../../app/repositories/message_repository.php';

function json_response(int $statusCode, array $payload): void
{
    http_response_code($statusCode);
    header('Content-Type: application/json; charset=UTF-8');
    header('Cache-Control: no-store');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

if (!request_method_is('GET')) {
    json_response(405, ['error' => 'Method not allowed.']);
}

$userId = current_user_id();

if ($userId === null) {
    json_response(401, ['error' => 'Authentication required.']);
}

$conversationValue = $_GET['conversation_id'] ?? '';
$conversationId = is_string($conversationValue) && ctype_digit($conversationValue)
    ? (int) $conversationValue
    : 0;

if ($conversationId <= 0) {
    json_response(400, ['error' => 'A valid conversation ID is required.']);
}

try {
    $conversation = find_conversation_for_user($pdo, $conversationId, $userId);

    if ($conversation === null || !are_connected($pdo, $userId, (int) $conversation['other_user_id'])) {
        json_response(404, ['error' => 'Conversation not found.']);
    }

    mark_conversation_messages_read($pdo, $conversationId, $userId);
    $messages = array_map(
        static function (array $message) use ($userId): array {
            return [
                'id' => (int) $message['id'],
                'sender_user_id' => (int) $message['sender_user_id'],
                'body' => (string) $message['body'],
                'created_at' => (string) $message['created_at'],
                'read_at' => $message['read_at'],
                'is_mine' => (int) $message['sender_user_id'] === $userId,
            ];
        },
        list_conversation_messages($pdo, $conversationId)
    );

    json_response(200, [
        'conversation' => [
            'id' => (int) $conversation['id'],
            'other_user_id' => (int) $conversation['other_user_id'],
            'other_user_name' => (string) $conversation['other_user_name'],
        ],
        'messages' => $messages,
    ]);
} catch (PDOException $exception) {
    error_log('Loading messages API failed: ' . $exception->getMessage());
    json_response(500, ['error' => 'Service unavailable.']);
}
