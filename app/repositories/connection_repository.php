<?php
declare(strict_types=1);

// Contains database queries for connection requests and accepted connections.

function normalize_connection_pair(int $firstUserId, int $secondUserId): array
{
    if ($firstUserId <= 0 || $secondUserId <= 0 || $firstUserId === $secondUserId) {
        throw new InvalidArgumentException('A connection requires two different users.');
    }

    return $firstUserId < $secondUserId
        ? [$firstUserId, $secondUserId]
        : [$secondUserId, $firstUserId];
}

function active_user_exists(PDO $pdo, int $userId): bool
{
    $statement = $pdo->prepare(
        'SELECT 1
         FROM users
         WHERE id = :user_id AND is_active = 1
         LIMIT 1'
    );
    $statement->execute(['user_id' => $userId]);

    return $statement->fetchColumn() !== false;
}

function connection_request_select(): string
{
    return 'SELECT cr.id, cr.user_low_id, cr.user_high_id,
                   cr.requester_user_id, cr.recipient_user_id,
                   cr.status, cr.message, cr.created_at,
                   cr.updated_at, cr.responded_at,
                   COALESCE(requester_profile.display_name, \'CoBuild member\') AS requester_name,
                   COALESCE(recipient_profile.display_name, \'CoBuild member\') AS recipient_name,
                   requester_profile.photo_filename AS requester_photo,
                   recipient_profile.photo_filename AS recipient_photo
            FROM connection_requests cr
            INNER JOIN users requester ON requester.id = cr.requester_user_id
            INNER JOIN users recipient ON recipient.id = cr.recipient_user_id
            LEFT JOIN profiles requester_profile ON requester_profile.user_id = requester.id
            LEFT JOIN profiles recipient_profile ON recipient_profile.user_id = recipient.id';
}

function find_connection_request_between(PDO $pdo, int $firstUserId, int $secondUserId): ?array
{
    [$userLowId, $userHighId] = normalize_connection_pair($firstUserId, $secondUserId);
    $statement = $pdo->prepare(
        connection_request_select() . '
         WHERE cr.user_low_id = :user_low_id
           AND cr.user_high_id = :user_high_id
           AND requester.is_active = 1
           AND recipient.is_active = 1
         LIMIT 1'
    );
    $statement->execute([
        'user_low_id' => $userLowId,
        'user_high_id' => $userHighId,
    ]);
    $request = $statement->fetch();

    return $request === false ? null : $request;
}

function find_connection_request_by_id(PDO $pdo, int $requestId): ?array
{
    $statement = $pdo->prepare(
        connection_request_select() . '
         WHERE cr.id = :request_id
           AND requester.is_active = 1
           AND recipient.is_active = 1
         LIMIT 1'
    );
    $statement->execute(['request_id' => $requestId]);
    $request = $statement->fetch();

    return $request === false ? null : $request;
}

function list_incoming_connection_requests(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        connection_request_select() . '
         WHERE cr.recipient_user_id = :user_id
           AND cr.status = \'pending\'
           AND requester.is_active = 1
           AND recipient.is_active = 1
         ORDER BY cr.created_at DESC, cr.id DESC'
    );
    $statement->execute(['user_id' => $userId]);

    return $statement->fetchAll();
}

function list_outgoing_connection_requests(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        connection_request_select() . '
         WHERE cr.requester_user_id = :user_id
           AND cr.status = \'pending\'
           AND requester.is_active = 1
           AND recipient.is_active = 1
         ORDER BY cr.created_at DESC, cr.id DESC'
    );
    $statement->execute(['user_id' => $userId]);

    return $statement->fetchAll();
}

function list_accepted_connections(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        'SELECT cr.id, cr.updated_at, cr.responded_at,
                CASE
                    WHEN cr.requester_user_id = :user_id_for_case
                    THEN cr.recipient_user_id
                    ELSE cr.requester_user_id
                END AS other_user_id,
                CASE
                    WHEN cr.requester_user_id = :user_id_for_name_case
                    THEN COALESCE(recipient_profile.display_name, \'CoBuild member\')
                    ELSE COALESCE(requester_profile.display_name, \'CoBuild member\')
                END AS other_user_name,
                CASE
                    WHEN cr.requester_user_id = :user_id_for_photo_case
                    THEN recipient_profile.photo_filename
                    ELSE requester_profile.photo_filename
                END AS other_user_photo
         FROM connection_requests cr
         INNER JOIN users requester ON requester.id = cr.requester_user_id
         INNER JOIN users recipient ON recipient.id = cr.recipient_user_id
         LEFT JOIN profiles requester_profile ON requester_profile.user_id = requester.id
         LEFT JOIN profiles recipient_profile ON recipient_profile.user_id = recipient.id
         WHERE (cr.requester_user_id = :user_id_for_requester
                OR cr.recipient_user_id = :user_id_for_recipient)
           AND cr.status = \'accepted\'
           AND requester.is_active = 1
           AND recipient.is_active = 1
         ORDER BY cr.updated_at DESC, cr.id DESC'
    );
    $statement->execute([
        'user_id_for_case' => $userId,
        'user_id_for_name_case' => $userId,
        'user_id_for_photo_case' => $userId,
        'user_id_for_requester' => $userId,
        'user_id_for_recipient' => $userId,
    ]);

    return $statement->fetchAll();
}

function insert_connection_request(
    PDO $pdo,
    int $requesterUserId,
    int $recipientUserId,
    string $message
): int {
    [$userLowId, $userHighId] = normalize_connection_pair($requesterUserId, $recipientUserId);
    $statement = $pdo->prepare(
        'INSERT INTO connection_requests (
            user_low_id, user_high_id, requester_user_id, recipient_user_id, message
         ) VALUES (
            :user_low_id, :user_high_id, :requester_user_id, :recipient_user_id, :message
         )'
    );
    $statement->execute([
        'user_low_id' => $userLowId,
        'user_high_id' => $userHighId,
        'requester_user_id' => $requesterUserId,
        'recipient_user_id' => $recipientUserId,
        'message' => $message,
    ]);

    return (int) $pdo->lastInsertId();
}

function reopen_connection_request(
    PDO $pdo,
    int $requestId,
    int $requesterUserId,
    int $recipientUserId,
    string $message
): void {
    [$userLowId, $userHighId] = normalize_connection_pair($requesterUserId, $recipientUserId);
    $statement = $pdo->prepare(
        'UPDATE connection_requests
         SET user_low_id = :user_low_id,
             user_high_id = :user_high_id,
             requester_user_id = :requester_user_id,
             recipient_user_id = :recipient_user_id,
             status = \'pending\',
             message = :message,
             responded_at = NULL
         WHERE id = :request_id'
    );
    $statement->execute([
        'user_low_id' => $userLowId,
        'user_high_id' => $userHighId,
        'requester_user_id' => $requesterUserId,
        'recipient_user_id' => $recipientUserId,
        'message' => $message,
        'request_id' => $requestId,
    ]);
}

function update_connection_request_status(
    PDO $pdo,
    int $requestId,
    int $userId,
    string $status
): bool {
    if ($status === 'canceled') {
        $column = 'requester_user_id';
    } elseif ($status === 'accepted' || $status === 'declined') {
        $column = 'recipient_user_id';
    } else {
        throw new InvalidArgumentException('Unsupported connection request status.');
    }

    $statement = $pdo->prepare(
        "UPDATE connection_requests
         SET status = :status, responded_at = CURRENT_TIMESTAMP
         WHERE id = :request_id
           AND {$column} = :user_id
           AND status = 'pending'"
    );
    $statement->execute([
        'status' => $status,
        'request_id' => $requestId,
        'user_id' => $userId,
    ]);

    return $statement->rowCount() === 1;
}

function are_connected(PDO $pdo, int $firstUserId, int $secondUserId): bool
{
    [$userLowId, $userHighId] = normalize_connection_pair($firstUserId, $secondUserId);
    $statement = $pdo->prepare(
        "SELECT 1
         FROM connection_requests cr
         INNER JOIN users low_user ON low_user.id = cr.user_low_id
         INNER JOIN users high_user ON high_user.id = cr.user_high_id
         WHERE cr.user_low_id = :user_low_id
           AND cr.user_high_id = :user_high_id
           AND cr.status = 'accepted'
           AND low_user.is_active = 1
           AND high_user.is_active = 1
         LIMIT 1"
    );
    $statement->execute([
        'user_low_id' => $userLowId,
        'user_high_id' => $userHighId,
    ]);

    return $statement->fetchColumn() !== false;
}
