<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Validates connection requests and enforces request state transitions.

const CONNECTION_MESSAGE_MAX_LENGTH = 1000;

function connection_text_length(string $value): int
{
    return function_exists('mb_strlen') ? mb_strlen($value) : strlen($value);
}

function validate_connection_message($message): array
{
    if (!is_string($message) || trim($message) === '') {
        return ['Please include a message with your connection request.'];
    }

    if (connection_text_length(trim($message)) > CONNECTION_MESSAGE_MAX_LENGTH) {
        return ['Your connection message must be 1000 characters or fewer.'];
    }

    return [];
}

function connection_state(PDO $pdo, int $viewerId, int $otherUserId): string
{
    if ($viewerId === $otherUserId) {
        return 'self';
    }

    $request = find_connection_request_between($pdo, $viewerId, $otherUserId);

    if ($request === null) {
        return 'none';
    }

    if ($request['status'] === 'accepted') {
        return 'accepted';
    }

    if ($request['status'] === 'pending') {
        return (int) $request['requester_user_id'] === $viewerId
            ? 'outgoing_pending'
            : 'incoming_pending';
    }

    // The viewer's own request was declined; they may not send another one.
    if ($request['status'] === 'declined' && (int) $request['requester_user_id'] === $viewerId) {
        return 'declined_by_them';
    }

    return (string) $request['status'];
}

/**
 * After a decline, only the person who declined may start a new request.
 * Otherwise the person who was declined could keep re-sending requests.
 */
function is_blocked_by_decline(array $request, int $requesterUserId): bool
{
    return $request['status'] === 'declined'
        && (int) $request['requester_user_id'] === $requesterUserId;
}

function create_or_reopen_connection_request(
    PDO $pdo,
    int $requesterUserId,
    int $recipientUserId,
    string $message
): void {
    normalize_connection_pair($requesterUserId, $recipientUserId);

    if (!active_user_exists($pdo, $requesterUserId) || !active_user_exists($pdo, $recipientUserId)) {
        throw new DomainException('That user is not available for connection requests.');
    }

    $message = trim($message);
    $errors = validate_connection_message($message);

    if ($errors !== []) {
        throw new DomainException($errors[0]);
    }

    $existing = find_connection_request_between($pdo, $requesterUserId, $recipientUserId);

    if ($existing !== null) {
        if ($existing['status'] === 'pending') {
            throw new DomainException('A connection request is already pending for this user.');
        }

        if ($existing['status'] === 'accepted') {
            throw new DomainException('You are already connected with this user.');
        }

        if (is_blocked_by_decline($existing, $requesterUserId)) {
            throw new DomainException('Your earlier request to this member was declined, so you cannot send another one.');
        }
    }

    $pdo->beginTransaction();

    try {
        if ($existing === null) {
            insert_connection_request($pdo, $requesterUserId, $recipientUserId, $message);
        } else {
            reopen_connection_request(
                $pdo,
                (int) $existing['id'],
                $requesterUserId,
                $recipientUserId,
                $message
            );
        }

        $pdo->commit();
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        throw $exception;
    }
}

function change_connection_request_status(
    PDO $pdo,
    int $requestId,
    int $userId,
    string $status
): void {
    $request = find_connection_request_by_id($pdo, $requestId);

    if ($request === null || $request['status'] !== 'pending') {
        throw new DomainException('That connection request is no longer pending.');
    }

    $isRecipientAction = in_array($status, ['accepted', 'declined'], true)
        && (int) $request['recipient_user_id'] === $userId;
    $isRequesterCancel = $status === 'canceled'
        && (int) $request['requester_user_id'] === $userId;

    if (!$isRecipientAction && !$isRequesterCancel) {
        throw new DomainException('You are not allowed to change this request.');
    }

    if (!update_connection_request_status($pdo, $requestId, $userId, $status)) {
        throw new DomainException('That connection request could not be updated.');
    }
}

function get_or_create_connected_conversation(PDO $pdo, int $viewerId, int $otherUserId): int
{
    if (!are_connected($pdo, $viewerId, $otherUserId)) {
        throw new DomainException('Messaging is available only after a request is accepted.');
    }

    return find_or_create_conversation($pdo, $viewerId, $otherUserId);
}

function validate_message_body($body): array
{
    if (!is_string($body) || trim($body) === '') {
        return ['Message cannot be empty.'];
    }

    if (connection_text_length(trim($body)) > 5000) {
        return ['Message must be 5000 characters or fewer.'];
    }

    return [];
}
