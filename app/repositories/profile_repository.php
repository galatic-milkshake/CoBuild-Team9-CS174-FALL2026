<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Contains database queries for profiles, skills, and interests.

// Columns the owner can edit through edit-profile.php.
// These names are fixed here and are never taken from user input,
// so they are safe to place into the SQL text below.
// Mission and vision now belong to each Interest Map card, so the old
// profile-level columns are kept as they are and no longer edited here.
const PROFILE_EDITABLE_COLUMNS = [
    'display_name',
    'headline',
    'background',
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
 * Does the profiles table have the photo_path column yet?
 *
 * Profile photos need database/migrations/2026-12-04-profile-photos.sql. Until
 * that has run on a server, every query leaves the column out and the site
 * shows initials avatars, so deploying the code first cannot break pages.
 */
function profiles_have_photo_column(PDO $pdo): bool
{
    static $known = [];
    $key = spl_object_id($pdo);

    if (!array_key_exists($key, $known)) {
        try {
            $known[$key] = $pdo->query("SHOW COLUMNS FROM profiles LIKE 'photo_path'")->fetch() !== false;
        } catch (PDOException $exception) {
            $known[$key] = false;
        }
    }

    return $known[$key];
}

/** SQL for the photo column, or NULL when the migration has not run yet. */
function profile_photo_select(PDO $pdo, string $tableAlias = 'p'): string
{
    return profiles_have_photo_column($pdo) ? $tableAlias . '.photo_path' : 'NULL AS photo_path';
}

/**
 * Returns the profile of an active user, or null if the user has no profile
 * or the account is disabled.
 */
function find_profile(PDO $pdo, int $userId): ?array
{
    $statement = $pdo->prepare(
        'SELECT p.user_id, p.display_name, ' . profile_photo_select($pdo) . ', p.headline, p.background, p.mission,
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
 * Returns editable Interest Map cards. Existing profiles without cards are
 * represented from the legacy profile-level fields until their next save.
 *
 * @return array<int, array<string, mixed>>
 */
/**
 * Does profile_interest_cards have the mission and vision columns yet?
 *
 * They come from database/migrations/2026-12-05-interest-card-mission-vision.sql.
 * Until that has run, cards are read and saved without them, so deploying the
 * code first cannot break pages.
 */
function interest_cards_have_mission_columns(PDO $pdo): bool
{
    static $known = [];
    $key = spl_object_id($pdo);

    if (!array_key_exists($key, $known)) {
        try {
            $known[$key] = $pdo->query("SHOW COLUMNS FROM profile_interest_cards LIKE 'vision'")->fetch() !== false;
        } catch (PDOException $exception) {
            $known[$key] = false;
        }
    }

    return $known[$key];
}

function find_profile_interest_cards(PDO $pdo, int $userId): array
{
    $cards = [];
    $missionColumns = interest_cards_have_mission_columns($pdo) ? 'mission, vision, ' : '';

    try {
        $statement = $pdo->prepare(
            'SELECT id, interest_name, ' . $missionColumns . 'tags, collaboration_type, time_commitment,
                    availability, work_mode, working_preferences,
                    offered_skills, wanted_skills, sort_order
             FROM profile_interest_cards
             WHERE user_id = :user_id
             ORDER BY sort_order, id'
        );
        $statement->execute(['user_id' => $userId]);

        foreach ($statement->fetchAll() as $row) {
            $cards[] = [
                'id' => (int) $row['id'],
                'interest' => (string) $row['interest_name'],
                'mission' => $row['mission'] ?? null,
                'vision' => $row['vision'] ?? null,
                'tags' => decode_profile_string_list($row['tags']),
                'collaboration_type' => $row['collaboration_type'],
                'time_commitment' => $row['time_commitment'],
                'availability' => $row['availability'],
                'work_mode' => $row['work_mode'],
                'working_preferences' => $row['working_preferences'],
                'offered_skills' => decode_profile_id_list($row['offered_skills']),
                'wanted_skills' => decode_profile_id_list($row['wanted_skills']),
            ];
        }
    } catch (PDOException $exception) {
        // The migration may not have run yet. Keep old profiles readable.
        $cards = [];
    }

    if ($cards !== []) {
        return $cards;
    }

    $profile = find_profile($pdo, $userId);
    if ($profile === null) {
        return [];
    }

    $legacySkills = find_profile_skills($pdo, $userId);
    foreach (find_profile_interests($pdo, $userId) as $interestName) {
        // Older profiles kept one mission and vision; show them on the first card.
        $isFirst = $cards === [];
        $cards[] = [
            'id' => null,
            'interest' => $interestName,
            'mission' => $isFirst ? $profile['mission'] : null,
            'vision' => $isFirst ? $profile['vision'] : null,
            'tags' => [],
            'collaboration_type' => $profile['collaboration_type'],
            'time_commitment' => $profile['time_commitment'],
            'availability' => $profile['availability'],
            'work_mode' => $profile['work_mode'],
            'working_preferences' => $profile['working_preferences'],
            'offered_skills' => array_keys($legacySkills['offered']),
            'wanted_skills' => array_keys($legacySkills['wanted']),
        ];
    }

    return $cards;
}

/** @return string[] */
function decode_profile_string_list(?string $encoded): array
{
    $decoded = $encoded !== null ? json_decode($encoded, true) : [];
    if (!is_array($decoded)) {
        return [];
    }

    return array_values(array_filter($decoded, static fn ($value): bool => is_string($value) && trim($value) !== ''));
}

/** @return int[] */
function decode_profile_id_list(?string $encoded): array
{
    $decoded = $encoded !== null ? json_decode($encoded, true) : [];
    if (!is_array($decoded)) {
        return [];
    }

    $ids = [];
    foreach ($decoded as $value) {
        if (is_int($value) && $value > 0) {
            $ids[$value] = $value;
        } elseif (is_string($value) && ctype_digit($value) && (int) $value > 0) {
            $ids[(int) $value] = (int) $value;
        }
    }

    return array_values($ids);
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
 * Create any user-entered skills that are not already in the shared list.
 *
 * @param string[] $names
 * @return array<string, int> Normalized skill name to database ID.
 */
function ensure_profile_skill_names(PDO $pdo, array $names): array
{
    $uniqueNames = [];
    foreach ($names as $name) {
        if (!is_string($name) || trim($name) === '') {
            continue;
        }
        $normalized = preg_replace('/\s+/u', ' ', trim($name)) ?? trim($name);
        $key = function_exists('mb_strtolower') ? mb_strtolower($normalized) : strtolower($normalized);
        $uniqueNames[$key] = $normalized;
    }

    if ($uniqueNames === []) {
        return [];
    }

    $insert = $pdo->prepare('INSERT IGNORE INTO skills (name) VALUES (:name)');
    foreach ($uniqueNames as $name) {
        $insert->execute(['name' => $name]);
    }

    $skillIdsByName = [];
    foreach (list_skills($pdo) as $skillId => $skillName) {
        $key = function_exists('mb_strtolower') ? mb_strtolower((string) $skillName) : strtolower((string) $skillName);
        if (isset($uniqueNames[$key])) {
            $skillIdsByName[$key] = (int) $skillId;
        }
    }

    return $skillIdsByName;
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
 * Replace the user's Interest Map cards and return aggregate legacy IDs.
 * This helper runs inside the caller's transaction.
 *
 * @param array<int, array<string, mixed>> $interestCards
 * @return array{0: int[], 1: int[], 2: int[]}
 */
function replace_interest_card_rows(PDO $pdo, int $userId, array $interestCards): array
{
    $pdo->prepare('DELETE FROM profile_interest_cards WHERE user_id = :user_id')
        ->execute(['user_id' => $userId]);

    $hasMission = interest_cards_have_mission_columns($pdo);
    $insertCard = $pdo->prepare(
        'INSERT INTO profile_interest_cards (
            user_id, interest_name, ' . ($hasMission ? 'mission, vision, ' : '') . 'tags, collaboration_type, time_commitment,
            availability, work_mode, working_preferences, offered_skills,
            wanted_skills, sort_order
         ) VALUES (
            :user_id, :interest_name, ' . ($hasMission ? ':mission, :vision, ' : '') . ':tags, :collaboration_type, :time_commitment,
            :availability, :work_mode, :working_preferences, :offered_skills,
            :wanted_skills, :sort_order
         )'
    );
    $interestStatement = $pdo->prepare(
        'INSERT INTO interests (name) VALUES (:name)
         ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)'
    );

    $offeredSkillIds = [];
    $wantedSkillIds = [];
    $interestIds = [];

    foreach ($interestCards as $sortOrder => $card) {
        $cardOfferedSkills = array_values(array_unique($card['offered_skills']));
        $cardWantedSkills = array_values(array_unique($card['wanted_skills']));
        $offeredSkillIds = array_merge($offeredSkillIds, $cardOfferedSkills);
        $wantedSkillIds = array_merge($wantedSkillIds, $cardWantedSkills);

        $cardValues = [
            'user_id' => $userId,
            'interest_name' => $card['interest'],
            'tags' => json_encode($card['tags'], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
            'collaboration_type' => $card['collaboration_type'],
            'time_commitment' => $card['time_commitment'],
            'availability' => $card['availability'],
            'work_mode' => $card['work_mode'],
            'working_preferences' => $card['working_preferences'],
            'offered_skills' => json_encode($cardOfferedSkills, JSON_THROW_ON_ERROR),
            'wanted_skills' => json_encode($cardWantedSkills, JSON_THROW_ON_ERROR),
            'sort_order' => $sortOrder,
        ];
        if ($hasMission) {
            $cardValues['mission'] = $card['mission'] ?? null;
            $cardValues['vision'] = $card['vision'] ?? null;
        }
        $insertCard->execute($cardValues);

        $interestStatement->execute(['name' => $card['interest']]);
        $interestIds[] = (int) $pdo->lastInsertId();
    }

    return [
        array_values(array_unique($offeredSkillIds)),
        array_values(array_unique($wantedSkillIds)),
        array_values(array_unique($interestIds)),
    ];
}

/**
 * Keep the legacy aggregate tables synchronized for discovery and filters.
 *
 * @param int[] $offeredSkillIds
 * @param int[] $wantedSkillIds
 * @param int[] $interestIds
 */
function replace_profile_aggregates(
    PDO $pdo,
    int $userId,
    array $offeredSkillIds,
    array $wantedSkillIds,
    array $interestIds
): void {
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
}

/**
 * Save only the Interest Map feature without changing About, Location or
 * Contact details.
 *
 * @param array<int, array<string, mixed>> $interestCards
 */
function save_interest_cards(PDO $pdo, int $userId, array $interestCards): void
{
    $pdo->beginTransaction();

    try {
        [$offeredSkillIds, $wantedSkillIds, $interestIds] = replace_interest_card_rows(
            $pdo,
            $userId,
            $interestCards
        );

        $firstCard = $interestCards[0] ?? [];
        $pdo->prepare(
            'UPDATE profiles
             SET collaboration_type = :collaboration_type,
                 time_commitment = :time_commitment,
                 availability = :availability,
                 work_mode = :work_mode,
                 working_preferences = :working_preferences
             WHERE user_id = :user_id'
        )->execute([
            'user_id' => $userId,
            'collaboration_type' => $firstCard['collaboration_type'] ?? null,
            'time_commitment' => $firstCard['time_commitment'] ?? null,
            'availability' => $firstCard['availability'] ?? null,
            'work_mode' => $firstCard['work_mode'] ?? null,
            'working_preferences' => $firstCard['working_preferences'] ?? null,
        ]);

        replace_profile_aggregates($pdo, $userId, $offeredSkillIds, $wantedSkillIds, $interestIds);
        $pdo->commit();
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        throw $exception;
    }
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
    array $interestIds,
    ?array $interestCards = null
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

        if ($interestCards !== null) {
            [$offeredSkillIds, $wantedSkillIds, $interestIds] = replace_interest_card_rows(
                $pdo,
                $userId,
                $interestCards
            );
        }

        $offeredSkillIds = array_values(array_unique($offeredSkillIds));
        $wantedSkillIds = array_values(array_unique($wantedSkillIds));
        $interestIds = array_values(array_unique($interestIds));
        replace_profile_aggregates($pdo, $userId, $offeredSkillIds, $wantedSkillIds, $interestIds);

        $pdo->commit();
    } catch (Throwable $exception) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }

        throw $exception;
    }
}

/**
 * Set or clear the user's profile photo and return the previous path, so the
 * caller can delete the old file once the change is saved.
 */
function update_profile_photo(PDO $pdo, int $userId, ?string $photoPath): ?string
{
    if (!profiles_have_photo_column($pdo)) {
        throw new DomainException('Profile photos are not available yet.');
    }

    $statement = $pdo->prepare('SELECT photo_path FROM profiles WHERE user_id = :user_id');
    $statement->execute(['user_id' => $userId]);
    $previous = $statement->fetchColumn();

    $pdo->prepare('UPDATE profiles SET photo_path = :photo_path WHERE user_id = :user_id')
        ->execute(['photo_path' => $photoPath, 'user_id' => $userId]);

    return is_string($previous) ? $previous : null;
}
