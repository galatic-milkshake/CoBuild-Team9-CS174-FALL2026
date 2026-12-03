<?php
declare(strict_types=1);

require_once __DIR__ . '/../repositories/discovery_repository.php';
require_once __DIR__ . '/../repositories/user_repository.php';
require_once __DIR__ . '/../repositories/profile_repository.php';
require_once __DIR__ . '/compatibility_service.php';

function require_discovery_viewer(PDO $pdo): int
{
    $id = require_login();
    $user = find_user_by_id($pdo, $id);
    if ($user === null || !(bool) $user['is_active']) {
        logout_user();

        if (request_wants_json()) {
            respond_with_json(401, [
                'ok' => false,
                'message' => 'Your session has expired. Please log in again.',
            ]);
        }

        redirect_to('login.php');
    }
    return $id;
}

function discovery_filter_options(PDO $pdo): array
{
    return [
        'skill' => ['Offered skill', list_skills($pdo)],
        'interest' => ['Interest', list_interests($pdo)],
        'collaboration_type' => ['Collaboration type', PROFILE_COLLABORATION_TYPES],
        'time_commitment' => ['Time commitment', PROFILE_TIME_COMMITMENTS],
    ];
}

/** Return validated filter values, the page number, and any user-facing errors. */
function validate_discovery_filters(array $input, array $options): array
{
    $filters = [];
    $errors = [];
    foreach ($options as $key => [$label, $choices]) {
        $value = $input[$key] ?? '';
        if ($value === '') {
            continue;
        }
        if (!is_string($value) || !array_key_exists($value, $choices)) {
            $errors[] = "Choose a valid $label option.";
            continue;
        }
        $filters[$key] = in_array($key, ['skill', 'interest'], true) ? (int) $value : $value;
    }

    $location = $input['location'] ?? '';
    if (!is_string($location) || !preg_match('/\A[^\p{Cc}]{0,100}\z/u', $location)) {
        $errors[] = 'Enter a campus or city of up to 100 characters.';
    } elseif (trim($location) !== '') {
        $filters['location'] = trim($location);
    }

    $page = filter_var($input['page'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    if ($page === false || $page > intdiv(PHP_INT_MAX, DISCOVERY_PAGE_SIZE)) {
        $errors[] = 'Choose a valid results page.';
        $page = 1;
    }

    return [$filters, $page, $errors];
}

function discovery_card_data(PDO $pdo, int $viewerId, array $candidates): array
{
    if ($candidates === []) {
        return [];
    }
    $viewer = find_profile($pdo, $viewerId);
    $viewerSkills = find_profile_skills($pdo, $viewerId);
    $viewerInterests = find_profile_interests($pdo, $viewerId);
    $skillOptions = list_skills($pdo);

    foreach ($candidates as &$candidate) {
        $id = (int) $candidate['user_id'];
        $skills = find_profile_skills($pdo, $id);
        $interests = find_profile_interests($pdo, $id);
        $interestCards = find_profile_interest_cards($pdo, $id);
        foreach ($interestCards as &$interestCard) {
            $interestCard['offered_skill_names'] = array_values(array_filter(array_map(
                static fn (int $skillId): ?string => $skillOptions[$skillId] ?? null,
                $interestCard['offered_skills']
            )));
            $interestCard['wanted_skill_names'] = array_values(array_filter(array_map(
                static fn (int $skillId): ?string => $skillOptions[$skillId] ?? null,
                $interestCard['wanted_skills']
            )));
        }
        unset($interestCard);
        $candidate['interest_cards'] = $interestCards;
        $candidate['offered_skills'] = $skills['offered'];
        $candidate['wanted_skills'] = $skills['wanted'];
        $candidate['interests'] = $interests;
        $candidate['reasons'] = compatibility_reasons($viewer, $candidate, $viewerSkills, $skills, $viewerInterests, $interests);
    }
    unset($candidate);

    return $candidates;
}
