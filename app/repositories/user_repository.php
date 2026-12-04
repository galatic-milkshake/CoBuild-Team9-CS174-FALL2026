<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Contains database queries for user accounts.
function find_user_by_email(PDO $pdo, string $email): ?array
{
    $statement = $pdo->prepare(
        'SELECT id, email, password_hash, is_active, last_login_at, created_at, updated_at
         FROM users
         WHERE email = :email
         LIMIT 1'
    );
    $statement->execute(['email' => strtolower(trim($email))]);
    $user = $statement->fetch();

    return $user === false ? null : $user;
}

function find_user_by_id(PDO $pdo, int $userId): ?array
{
    $statement = $pdo->prepare(
        'SELECT id, email, password_hash, is_active, last_login_at, created_at, updated_at
         FROM users
         WHERE id = :id
         LIMIT 1'
    );
    $statement->execute(['id' => $userId]);
    $user = $statement->fetch();

    return $user === false ? null : $user;
}

function create_user(PDO $pdo, string $email, string $passwordHash): int
{
    $statement = $pdo->prepare(
        'INSERT INTO users (email, password_hash)
         VALUES (:email, :password_hash)'
    );
    $statement->execute([
        'email' => strtolower(trim($email)),
        'password_hash' => $passwordHash,
    ]);

    return (int) $pdo->lastInsertId();
}

function find_user_by_linkedin_id(PDO $pdo, string $linkedinId): ?array
{
    $statement = $pdo->prepare(
        'SELECT id, email, password_hash, linkedin_id, is_active
         FROM users
         WHERE linkedin_id = :linkedin_id
         LIMIT 1'
    );
    $statement->execute(['linkedin_id' => $linkedinId]);
    $user = $statement->fetch();

    return $user === false ? null : $user;
}

/** Creates an account that signs in only with LinkedIn (no password). */
function create_linkedin_user(PDO $pdo, string $email, string $linkedinId): int
{
    $statement = $pdo->prepare(
        'INSERT INTO users (email, password_hash, linkedin_id)
         VALUES (:email, NULL, :linkedin_id)'
    );
    $statement->execute([
        'email' => strtolower(trim($email)),
        'linkedin_id' => $linkedinId,
    ]);

    return (int) $pdo->lastInsertId();
}

/** Links LinkedIn to an existing account that has none yet. Returns false if it already had one. */
function link_linkedin_id(PDO $pdo, int $userId, string $linkedinId): bool
{
    $statement = $pdo->prepare(
        'UPDATE users
         SET linkedin_id = :linkedin_id
         WHERE id = :id AND linkedin_id IS NULL'
    );
    $statement->execute(['linkedin_id' => $linkedinId, 'id' => $userId]);

    return $statement->rowCount() === 1;
}

function update_last_login(PDO $pdo, int $userId): void
{
    $statement = $pdo->prepare(
        'UPDATE users
         SET last_login_at = CURRENT_TIMESTAMP
         WHERE id = :id'
    );
    $statement->execute(['id' => $userId]);
}

function update_user_password(PDO $pdo, int $userId, string $passwordHash): void
{
    $statement = $pdo->prepare(
        'UPDATE users
         SET password_hash = :password_hash
         WHERE id = :id'
    );
    $statement->execute([
        'id' => $userId,
        'password_hash' => $passwordHash,
    ]);

    if ($statement->rowCount() !== 1) {
        throw new RuntimeException('The user password could not be updated.');
    }
}
