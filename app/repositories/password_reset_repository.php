<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Stores only hashed, single-use password-reset tokens.
function invalidate_password_reset_tokens(PDO $pdo, int $userId): void
{
    $statement = $pdo->prepare(
        'UPDATE password_reset_tokens
         SET used_at = CURRENT_TIMESTAMP
         WHERE user_id = :user_id AND used_at IS NULL'
    );
    $statement->execute(['user_id' => $userId]);
}

function create_password_reset_token(PDO $pdo, int $userId, string $tokenHash): void
{
    $statement = $pdo->prepare(
        'INSERT INTO password_reset_tokens (user_id, token_hash, expires_at)
         VALUES (:user_id, :token_hash, DATE_ADD(CURRENT_TIMESTAMP, INTERVAL 1 HOUR))'
    );
    $statement->execute([
        'user_id' => $userId,
        'token_hash' => $tokenHash,
    ]);
}

/**
 * @return array{id: int, user_id: int, email: string}|null
 */
function find_valid_password_reset_token(PDO $pdo, string $token, bool $forUpdate = false): ?array
{
    $sql =
        'SELECT pr.id, pr.user_id, u.email
         FROM password_reset_tokens pr
         INNER JOIN users u ON u.id = pr.user_id
         WHERE pr.token_hash = :token_hash
           AND pr.used_at IS NULL
           AND pr.expires_at > CURRENT_TIMESTAMP
           AND u.is_active = 1
         LIMIT 1';
    if ($forUpdate) {
        $sql .= ' FOR UPDATE';
    }

    $statement = $pdo->prepare($sql);
    $statement->execute(['token_hash' => hash('sha256', $token)]);
    $reset = $statement->fetch();

    if ($reset === false) {
        return null;
    }

    return [
        'id' => (int) $reset['id'],
        'user_id' => (int) $reset['user_id'],
        'email' => (string) $reset['email'],
    ];
}

function mark_password_reset_token_used(PDO $pdo, int $tokenId): void
{
    $statement = $pdo->prepare(
        'UPDATE password_reset_tokens
         SET used_at = CURRENT_TIMESTAMP
         WHERE id = :id AND used_at IS NULL'
    );
    $statement->execute(['id' => $tokenId]);

    if ($statement->rowCount() !== 1) {
        throw new RuntimeException('The password reset token is no longer available.');
    }
}
