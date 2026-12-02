<?php
declare(strict_types=1);

// Contains database queries for profiles, skills, and interests.

// Columns the owner can edit through edit-profile.php.
// These names are fixed here and are never taken from user input,
// so they are safe to place into the SQL text below.
const PROFILE_EDITABLE_COLUMNS = [
    'display_name',
    'headline',
    'background',
    'mission',
    'vision',
    'collaboration_type',
    'time_commitment',
    'availability',
    'work_mode',
    'working_preferences',
    'campus',
    'city',
    'contact_email',
    'contact_link',
    'contact_visibility',
];

/**
 * Returns the profile of an active user, or null if the user has no profile
 * or the account is disabled.
 */
function find_profile(PDO $pdo, int $userId): ?array
{
    $statement = $pdo->prepare(
        'SELECT p.user_id, p.display_name, p.photo_filename, p.headline, p.background, p.mission,
                p.vision, p.collaboration_type, p.time_commitment, p.availability,
                p.work_mode, p.working_preferences, p.campus, p.city,
                p.contact_email, p.contact_link, p.contact_visibility,
                p.created_at, p.updated_at
         FROM profiles p
         INNER JOIN users u ON u.id = p.user_id
         WHERE p.user_id = :user_id
           AND u.is_active = 1
         LIMIT 1'
    );
    $statement->execute(['user_id' => $userId]);
    $profile = $statement->fetch();

    return $profile === false ? null : $profile;
}

/**
 * Returns the user's skills grouped by type:
 * ['offered' => [id => name, ...], 'wanted' => [id => name, ...]].
 */
function find_profile_skills(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        'SELECT s.id, s.name, ps.skill_type
         FROM profile_skills ps
         INNER JOIN skills s ON s.id = ps.skill_id
         WHERE ps.user_id = :user_id
         ORDER BY s.name'
    );
    $statement->execute(['user_id' => $userId]);

    $skills = ['offered' => [], 'wanted' => []];

    foreach ($statement->fetchAll() as $row) {
        $skills[$row['skill_type']][(int) $row['id']] = $row['name'];
    }

    return $skills;
}

/**
 * Returns the user's interests as [id => name, ...].
 */
function find_profile_interests(PDO $pdo, int $userId): array
{
    $statement = $pdo->prepare(
        'SELECT i.id, i.name
         FROM profile_interests pi
         INNER JOIN interests i ON i.id = pi.interest_id
         WHERE pi.user_id = :user_id
         ORDER BY i.name'
    );
    $statement->execute(['user_id' => $userId]);

    $interests = [];

    foreach ($statement->fetchAll() as $row) {
        $interests[(int) $row['id']] = $row['name'];
    }

    return $interests;
}

/**
 * Returns every skill users can choose, as [id => name, ...].
 */
function list_skills(PDO $pdo): array
{
    $rows = $pdo->query('SELECT id, name FROM skills ORDER BY name')->fetchAll();

    return array_column($rows, 'name', 'id');
}

/**
 * Returns every interest users can choose, as [id => name, ...].
 */
function list_interests(PDO $pdo): array
{
    $rows = $pdo->query('SELECT id, name FROM interests ORDER BY name')->fetchAll();

    return array_column($rows, 'name', 'id');
}

/**
 * Creates or updates the user's profile and replaces their skills and
 * interests in one transaction, so a failure leaves the old profile intact.
 *
 * @param array<string, string|null> $fields Validated values keyed by PROFILE_EDITABLE_COLUMNS.
 * @param int[] $offeredSkillIds
 * @param int[] $wantedSkillIds
 * @param int[] $interestIds
 */
function save_profile(
    PDO $pdo,
    int $userId,
    array $fields,
    array $offeredSkillIds,
    array $wantedSkillIds,
    array $interestIds
): void {
    $params = ['user_id' => $userId];

    foreach (PROFILE_EDITABLE_COLUMNS as $column) {
        $params[$column] = $fields[$column] ?? null;
    }

    $pdo->beginTransaction();

    try {
        // Lock the existing row (if any) so two saves cannot interleave.
        $existing = $pdo->prepare('SELECT user_id FROM profiles WHERE user_id = :user_id FOR UPDATE');
        $existing->execute(['user_id' => $userId]);

        if ($existing->fetchColumn() === false) {
            $columns = implode(', ', PROFILE_EDITABLE_COLUMNS);
            $placeholders = ':' . implode(', :', PROFILE_EDITABLE_COLUMNS);
            $sql = "INSERT INTO profiles (user_id, {$columns}) VALUES (:user_id, {$placeholders})";
        } else {
            $assignments = implode(', ', array_map(
                static fn (string $column): string => "{$column} = :{$column}",
                PROFILE_EDITABLE_COLUMNS
            ));
            $sql = "UPDATE profiles SET {$assignments} WHERE user_id = :user_id";
        }

        $pdo->prepare($sql)->execute($params);

        $pdo->prepare('DELETE FROM profile_skills WHERE user_id = :user_id')
            ->execute(['user_id' => $userId]);
        $insertSkill = $pdo->prepare(
            'INSERT INTO profile_skills (user_id, skill_id, skill_type)
             VALUES (:user_id, :skill_id, :skill_type)'
        );

        foreach (['offered' => $offeredSkillIds, 'wanted' => $wantedSkillIds] as $skillType => $skillIds) {
            foreach ($skillIds as $skillId) {
                $insertSkill->execute([
                    'user_id' => $userId,
                    'skill_id' => $skillId,
                    'skill_type' => $skillType,
                ]);
            }
        }

        $pdo->prepare('DELETE FROM profile_interests WHERE user_id = :user_id')
            ->execute(['user_id' => $userId]);
        $insertInterest = $pdo->prepare(
            'INSERT INTO profile_interests (user_id, interest_id)
             VALUES (:user_id, :interest_id)'
        );

        foreach ($interestIds as $interestId) {
            $insertInterest->execute([
                'user_id' => $userId,
                'interest_id' => $interestId,
            ]);
        }

        $pdo->commit();
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        throw $exception;
    }
}

/**
 * Sets (or clears, with null) the user's photo and returns the previous
 * file name, so the caller can delete the old file.
 * The profile row must already exist.
 */
function set_profile_photo(PDO $pdo, int $userId, ?string $photoFilename): ?string
{
    $pdo->beginTransaction();

    try {
        $current = $pdo->prepare('SELECT photo_filename FROM profiles WHERE user_id = :user_id FOR UPDATE');
        $current->execute(['user_id' => $userId]);
        $previous = $current->fetchColumn();

        $pdo->prepare('UPDATE profiles SET photo_filename = :photo_filename WHERE user_id = :user_id')
            ->execute(['photo_filename' => $photoFilename, 'user_id' => $userId]);

        $pdo->commit();
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        throw $exception;
    }

    return is_string($previous) ? $previous : null;
}
