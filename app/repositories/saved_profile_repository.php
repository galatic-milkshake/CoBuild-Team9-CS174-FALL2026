<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/discovery_repository.php';

function list_saved_profiles(PDO $pdo, int $saverId): array
{
    $statement = $pdo->prepare(
        'SELECT ' . discovery_profile_columns($pdo) . ', 1 AS is_saved
         FROM saved_profiles sp
         INNER JOIN profiles p ON p.user_id = sp.target_user_id
         INNER JOIN users u ON u.id = p.user_id AND u.is_active = 1
         WHERE sp.saver_user_id = :saver
         ORDER BY sp.created_at DESC, sp.target_user_id DESC'
    );
    $statement->execute(['saver' => $saverId]);

    return $statement->fetchAll();
}

function save_discovery_profile(PDO $pdo, int $saverId, int $targetId): void
{
    // The shared primary key makes repeat saves idempotent and preserves the original date.
    $statement = $pdo->prepare(
        'INSERT INTO saved_profiles (saver_user_id, target_user_id)
         VALUES (:saver, :target)
         ON DUPLICATE KEY UPDATE created_at = saved_profiles.created_at'
    );
    $statement->execute(['saver' => $saverId, 'target' => $targetId]);
}

function unsave_discovery_profile(PDO $pdo, int $saverId, int $targetId): void
{
    $statement = $pdo->prepare(
        'DELETE FROM saved_profiles WHERE saver_user_id = :saver AND target_user_id = :target'
    );
    $statement->execute(['saver' => $saverId, 'target' => $targetId]);
}
