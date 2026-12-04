<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';
require_once __DIR__ . '/profile_repository.php';

// The photo column is added by discovery_profile_columns() only when it exists.
const DISCOVERY_PROFILE_COLUMNS = 'p.user_id, p.display_name, p.headline, p.mission,
    p.collaboration_type, p.time_commitment, p.availability, p.work_mode,
    p.working_preferences, p.campus, p.city';

const DISCOVERY_PAGE_SIZE = 10;

/** Card columns for discovery queries, including the photo once its migration has run. */
function discovery_profile_columns(PDO $pdo): string
{
    return DISCOVERY_PROFILE_COLUMNS . ', ' . profile_photo_select($pdo);
}

/**
 * Search active profiles, excluding the viewer. Ranking happens after Interest Map matching.
 * Discover passes $excludeSaved so people the viewer has saved no longer appear there.
 */
function search_discovery_profiles(PDO $pdo, int $viewerId, array $filters, bool $excludeSaved = false): array
{
    $conditions = [
        'p.user_id <> :viewer',
        'u.is_active = 1',
        'NOT EXISTS (
            SELECT 1
            FROM connection_requests accepted_connection
            WHERE accepted_connection.status = \'accepted\'
              AND (
                  (accepted_connection.requester_user_id = :connected_viewer_as_requester
                   AND accepted_connection.recipient_user_id = p.user_id)
                  OR
                  (accepted_connection.recipient_user_id = :connected_viewer_as_recipient
                   AND accepted_connection.requester_user_id = p.user_id)
              )
        )',
    ];
    $params = [
        'viewer' => $viewerId,
        'saver' => $viewerId,
        'connected_viewer_as_requester' => $viewerId,
        'connected_viewer_as_recipient' => $viewerId,
    ];

    $filterSql = [
        'skill' => "EXISTS (SELECT 1 FROM profile_skills ps WHERE ps.user_id = p.user_id
                            AND ps.skill_type = 'offered' AND ps.skill_id = :skill)",
        'interest' => 'EXISTS (SELECT 1 FROM profile_interests pi WHERE pi.user_id = p.user_id
                               AND pi.interest_id = :interest)',
        'collaboration_type' => 'p.collaboration_type = :collaboration_type',
        'time_commitment' => 'p.time_commitment = :time_commitment',
        'location' => '(p.campus = :location OR p.city = :city)',
    ];

    foreach ($filterSql as $key => $condition) {
        if (isset($filters[$key])) {
            $conditions[] = $condition;
            $params[$key] = $filters[$key];
        }
    }
    if (isset($params['location'])) {
        $params['city'] = $params['location'];
    }

    if ($excludeSaved) {
        $conditions[] = 'sp.target_user_id IS NULL';
    }

    $where = implode(' AND ', $conditions);
    $statement = $pdo->prepare(
        'SELECT ' . discovery_profile_columns($pdo) . ', sp.target_user_id IS NOT NULL AS is_saved
         FROM profiles p
         INNER JOIN users u ON u.id = p.user_id
         LEFT JOIN saved_profiles sp ON sp.target_user_id = p.user_id AND sp.saver_user_id = :saver
         WHERE ' . $where . '
         ORDER BY p.display_name, p.user_id'
    );

    foreach ($params as $key => $value) {
        $statement->bindValue(':' . $key, $value, is_int($value) ? PDO::PARAM_INT : PDO::PARAM_STR);
    }
    $statement->execute();

    return $statement->fetchAll();
}
