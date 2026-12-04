<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Contains database queries for one-to-one conversations and messages.

function find_or_create_conversation(PDO $pdo, int $firstUserId, int $secondUserId): int
{
    [$userLowId, $userHighId] = normalize_connection_pair($firstUserId, $secondUserId);
    $statement = $pdo->prepare(
        'INSERT INTO conversations (user_low_id, user_high_id)
         VALUES (:user_low_id, :user_high_id)
         ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)'
    );
    $statement->execute([
        'user_low_id' => $userLowId,
        'user_high_id' => $userHighId,
    ]);

    return (int) $pdo->lastInsertId();
}

function find_conversation_for_user(PDO $pdo, int $conversationId, int $userId): ?array
{
    $statement = $pdo->prepare(
        'SELECT c.id, c.user_low_id, c.user_high_id,
                c.created_at, c.updated_at,
                CASE
                    WHEN c.user_low_id = :user_id_for_case
                    THEN c.user_high_id
                    ELSE c.user_low_id
                END AS other_user_id,
                CASE
                    WHEN c.user_low_id = :user_id_for_name_case
                    THEN COALESCE(high_profile.display_name, \'CoBuild member\')
                    ELSE COALESCE(low_profile.display_name, \'CoBuild member\')
                END AS other_user_name
         FROM conversations c
         INNER JOIN users low_user ON low_user.id = c.user_low_id
         INNER JOIN users high_user ON high_user.id = c.user_high_id
         LEFT JOIN profiles low_profile ON low_profile.user_id = low_user.id
         LEFT JOIN profiles high_profile ON high_profile.user_id = high_user.id
         WHERE c.id = :conversation_id
           AND (c.user_low_id = :user_id_for_low
                OR c.user_high_id = :user_id_for_high)
           AND low_user.is_active = 1
           AND high_user.is_active = 1
         LIMIT 1'
    );
    $statement->execute([
        'user_id_for_case' => $userId,
        'user_id_for_name_case' => $userId,
        'conversation_id' => $conversationId,
        'user_id_for_low' => $userId,
        'user_id_for_high' => $userId,
    ]);
    $conversation = $statement->fetch();

    return $conversation === false ? null : $conversation;
}

function list_conversations_for_user(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        'SELECT c.id, c.updated_at,
                CASE
                    WHEN c.user_low_id = :user_id_for_case
                    THEN c.user_high_id
                    ELSE c.user_low_id
                END AS other_user_id,
                CASE
                    WHEN c.user_low_id = :user_id_for_name_case
                    THEN COALESCE(high_profile.display_name, \'CoBuild member\')
                    ELSE COALESCE(low_profile.display_name, \'CoBuild member\')
                END AS other_user_name,
                latest.body AS latest_message,
                latest.created_at AS latest_message_at
         FROM conversations c
         INNER JOIN users low_user ON low_user.id = c.user_low_id
         INNER JOIN users high_user ON high_user.id = c.user_high_id
         LEFT JOIN profiles low_profile ON low_profile.user_id = low_user.id
         LEFT JOIN profiles high_profile ON high_profile.user_id = high_user.id
         LEFT JOIN messages latest
           ON latest.id = (
                SELECT newest.id
                FROM messages newest
                WHERE newest.conversation_id = c.id
                ORDER BY newest.created_at DESC, newest.id DESC
                LIMIT 1
           )
         WHERE (c.user_low_id = :user_id_for_low
                OR c.user_high_id = :user_id_for_high)
           AND low_user.is_active = 1
           AND high_user.is_active = 1
         ORDER BY c.updated_at DESC, c.id DESC'
    );
    $statement->execute([
        'user_id_for_case' => $userId,
        'user_id_for_name_case' => $userId,
        'user_id_for_low' => $userId,
        'user_id_for_high' => $userId,
    ]);

    return $statement->fetchAll();
}

function list_conversation_messages(PDO $pdo, int $conversationId, int $limit = 200): array
{
    $limit = max(1, min($limit, 500));
    $statement = $pdo->prepare(
        "SELECT id, conversation_id, sender_user_id, body, created_at, read_at
         FROM messages
         WHERE conversation_id = :conversation_id
         ORDER BY created_at ASC, id ASC
         LIMIT {$limit}"
    );
    $statement->execute(['conversation_id' => $conversationId]);

    return $statement->fetchAll();
}

function insert_message(PDO $pdo, int $conversationId, int $senderUserId, string $body): int
{
    $statement = $pdo->prepare(
        'INSERT INTO messages (conversation_id, sender_user_id, body)
         VALUES (:conversation_id, :sender_user_id, :body)'
    );
    $statement->execute([
        'conversation_id' => $conversationId,
        'sender_user_id' => $senderUserId,
        'body' => $body,
    ]);

    $pdo->prepare(
        'UPDATE conversations
         SET updated_at = CURRENT_TIMESTAMP
         WHERE id = :conversation_id'
    )->execute(['conversation_id' => $conversationId]);

    return (int) $pdo->lastInsertId();
}

function mark_conversation_messages_read(PDO $pdo, int $conversationId, int $readerUserId): void
{
    $statement = $pdo->prepare(
        'UPDATE messages
         SET read_at = CURRENT_TIMESTAMP
         WHERE conversation_id = :conversation_id
           AND sender_user_id <> :reader_user_id
           AND read_at IS NULL'
    );
    $statement->execute([
        'conversation_id' => $conversationId,
        'reader_user_id' => $readerUserId,
    ]);
}

/**
 * Conversations with messages the user has not read yet, newest first.
 * Each row has the conversation id, the other person, the unread count and
 * the newest unread message.
 */
function list_unread_conversations(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        'SELECT c.id,
                CASE
                    WHEN c.user_low_id = :user_id_for_case
                    THEN COALESCE(high_profile.display_name, \'CoBuild member\')
                    ELSE COALESCE(low_profile.display_name, \'CoBuild member\')
                END AS other_user_name,
                COUNT(m.id) AS unread_count,
                MAX(m.created_at) AS latest_unread_at,
                (SELECT newest.body
                 FROM messages newest
                 WHERE newest.conversation_id = c.id
                   AND newest.sender_user_id <> :user_id_for_body
                   AND newest.read_at IS NULL
                 ORDER BY newest.created_at DESC, newest.id DESC
                 LIMIT 1) AS latest_unread_body
         FROM conversations c
         INNER JOIN users low_user ON low_user.id = c.user_low_id
         INNER JOIN users high_user ON high_user.id = c.user_high_id
         LEFT JOIN profiles low_profile ON low_profile.user_id = low_user.id
         LEFT JOIN profiles high_profile ON high_profile.user_id = high_user.id
         INNER JOIN messages m
           ON m.conversation_id = c.id
          AND m.sender_user_id <> :user_id_for_sender
          AND m.read_at IS NULL
         WHERE (c.user_low_id = :user_id_for_low
                OR c.user_high_id = :user_id_for_high)
           AND low_user.is_active = 1
           AND high_user.is_active = 1
         GROUP BY c.id, c.user_low_id, low_profile.display_name, high_profile.display_name
         ORDER BY latest_unread_at DESC, c.id DESC'
    );
    $statement->execute([
        'user_id_for_case' => $userId,
        'user_id_for_sender' => $userId,
        'user_id_for_body' => $userId,
        'user_id_for_low' => $userId,
        'user_id_for_high' => $userId,
    ]);

    return $statement->fetchAll();
}
