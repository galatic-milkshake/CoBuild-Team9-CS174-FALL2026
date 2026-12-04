<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/discovery_repository.php';

/**
 * Does the saved_profile_groups table exist yet?
 *
 * It comes from database/migrations/2026-12-05-saved-profile-groups.sql. Until
 * that has run, saving works as before and Saved profiles are grouped by the
 * interest each person matches best.
 */
function saved_profile_groups_available(PDO $pdo): bool
{
    static $known = [];
    $key = spl_object_id($pdo);

    if (!array_key_exists($key, $known)) {
        try {
            $known[$key] = $pdo->query("SHOW TABLES LIKE 'saved_profile_groups'")->fetch() !== false;
        } catch (PDOException $exception) {
            $known[$key] = false;
        }
    }

    return $known[$key];
}

/**
 * Saved profiles, newest first. Each row has 'saved_groups': the projects or
 * groups the saver filed that person under (empty if none).
 */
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
    $profiles = $statement->fetchAll();

    $groupsByTarget = [];
    if (saved_profile_groups_available($pdo)) {
        $groups = $pdo->prepare(
            'SELECT target_user_id, label FROM saved_profile_groups
             WHERE saver_user_id = :saver
             ORDER BY created_at, label'
        );
        $groups->execute(['saver' => $saverId]);
        foreach ($groups->fetchAll() as $row) {
            $groupsByTarget[(int) $row['target_user_id']][] = (string) $row['label'];
        }
    }

    foreach ($profiles as &$profile) {
        $profile['saved_groups'] = $groupsByTarget[(int) $profile['user_id']] ?? [];
    }
    unset($profile);

    return $profiles;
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

/**
 * File a saved profile under one or more groups. Groups it is already in are kept.
 * Returns false if the profile is not saved.
 *
 * @param string[] $labels Already checked by clean_saved_group_labels().
 */
function add_saved_profile_groups(PDO $pdo, int $saverId, int $targetId, array $labels): bool
{
    $exists = $pdo->prepare(
        'SELECT 1 FROM saved_profiles WHERE saver_user_id = :saver AND target_user_id = :target'
    );
    $exists->execute(['saver' => $saverId, 'target' => $targetId]);
    if ($exists->fetchColumn() === false) {
        return false;
    }

    $insert = $pdo->prepare(
        'INSERT IGNORE INTO saved_profile_groups (saver_user_id, target_user_id, label)
         VALUES (:saver, :target, :label)'
    );
    foreach ($labels as $label) {
        $insert->execute(['saver' => $saverId, 'target' => $targetId, 'label' => $label]);
    }

    return true;
}

/**
 * Group names the saver has made, beyond their interest titles.
 *
 * @return string[]
 */
function list_saved_group_labels(PDO $pdo, int $saverId): array
{
    if (!saved_profile_groups_available($pdo)) {
        return [];
    }

    $statement = $pdo->prepare(
        'SELECT DISTINCT label FROM saved_profile_groups
         WHERE saver_user_id = :saver
         ORDER BY label'
    );
    $statement->execute(['saver' => $saverId]);

    return array_map('strval', $statement->fetchAll(PDO::FETCH_COLUMN));
}

function unsave_discovery_profile(PDO $pdo, int $saverId, int $targetId): void
{
    // Its groups are removed with it (ON DELETE CASCADE).
    $statement = $pdo->prepare(
        'DELETE FROM saved_profiles WHERE saver_user_id = :saver AND target_user_id = :target'
    );
    $statement->execute(['saver' => $saverId, 'target' => $targetId]);
}
