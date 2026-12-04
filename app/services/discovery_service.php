<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/../repositories/discovery_repository.php';
require_once __DIR__ . '/../repositories/user_repository.php';
require_once __DIR__ . '/../repositories/profile_repository.php';
require_once __DIR__ . '/../repositories/saved_profile_repository.php';
require_once __DIR__ . '/compatibility_service.php';
require_once __DIR__ . '/interest_category_service.php';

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

/**
 * Return the requested number of 10-profile batches for each interest section.
 * Invalid values are ignored so a malformed URL cannot change the query shape.
 *
 * @return array<int, int>
 */
function validate_discovery_more(array $input): array
{
    $rawMore = $input['more'] ?? [];
    if (!is_array($rawMore)) {
        return [];
    }

    $pages = [];
    foreach ($rawMore as $section => $page) {
        if (!is_scalar($section) || !is_scalar($page) || !ctype_digit((string) $section)) {
            continue;
        }

        $pageNumber = filter_var($page, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 100]]);
        if ($pageNumber !== false) {
            $pages[(int) $section] = $pageNumber;
        }
    }

    return $pages;
}

function discovery_normalize_text(?string $value): string
{
    $normalized = preg_replace('/[^\p{L}\p{N}]+/u', ' ', trim((string) $value)) ?? trim((string) $value);
    $normalized = preg_replace('/\s+/u', ' ', trim($normalized)) ?? trim($normalized);

    return function_exists('mb_strtolower') ? mb_strtolower($normalized) : strtolower($normalized);
}

/** @return string[] */
function discovery_text_tokens(?string $value): array
{
    $normalized = discovery_normalize_text($value);
    if ($normalized === '') {
        return [];
    }

    // Interest titles are often descriptive ("Payments app for student clubs"),
    // so words that describe any project must not count as a shared interest.
    $stopWords = [
        'a', 'an', 'and', 'at', 'by', 'for', 'from', 'in', 'my', 'of', 'on', 'our', 'the', 'to', 'with',
        'app', 'apps', 'tool', 'tools', 'project', 'projects', 'idea', 'ideas', 'platform', 'side',
        'student', 'students', 'campus', 'team', 'teams', 'teammate', 'teammates', 'group', 'groups',
        'new', 'start', 'starting', 'build', 'building', 'looking', 'partner', 'partners', 'online',
    ];
    $tokens = preg_split('/\s+/u', $normalized, -1, PREG_SPLIT_NO_EMPTY) ?: [];

    return array_values(array_unique(array_filter(
        $tokens,
        static fn (string $token): bool => profile_text_length($token) >= 2
            && !in_array($token, $stopWords, true)
    )));
}

/**
 * Compare two user-entered interest names without requiring exact spelling.
 * Higher values are better and zero means that the interests are unrelated.
 */
function discovery_interest_match_score(?string $viewerInterest, ?string $candidateInterest): int
{
    $viewerText = discovery_normalize_text($viewerInterest);
    $candidateText = discovery_normalize_text($candidateInterest);
    if ($viewerText === '' || $candidateText === '') {
        return 0;
    }
    if ($viewerText === $candidateText) {
        return 3;
    }

    $shorterLength = min(profile_text_length($viewerText), profile_text_length($candidateText));
    if ($shorterLength >= 4 && (str_contains($viewerText, $candidateText) || str_contains($candidateText, $viewerText))) {
        return 2;
    }

    $sharedTokens = array_intersect(
        discovery_text_tokens($viewerText),
        discovery_text_tokens($candidateText)
    );
    if ($sharedTokens !== []) {
        return 2;
    }

    if ($shorterLength >= 5) {
        similar_text($viewerText, $candidateText, $similarity);
        if ($similarity >= 65) {
            return 1;
        }
    }

    return 0;
}

/** @return string[] */
function discovery_shared_tags(array $viewerTags, array $candidateTags): array
{
    $viewerByKey = [];
    foreach ($viewerTags as $tag) {
        if (!is_string($tag)) {
            continue;
        }
        $key = discovery_normalize_text($tag);
        if ($key !== '') {
            $viewerByKey[$key] = trim($tag);
        }
    }

    $shared = [];
    foreach ($candidateTags as $tag) {
        if (!is_string($tag)) {
            continue;
        }
        $key = discovery_normalize_text($tag);
        if ($key !== '' && isset($viewerByKey[$key])) {
            $shared[$key] = $viewerByKey[$key];
        }
    }

    return array_values($shared);
}

function discovery_work_mode_match_score(?string $viewerMode, ?string $candidateMode): int
{
    $viewerMode = trim((string) $viewerMode);
    $candidateMode = trim((string) $candidateMode);
    if ($viewerMode === '' || $candidateMode === '') {
        return 0;
    }
    if ($viewerMode === $candidateMode) {
        return 2;
    }
    if (in_array('hybrid', [$viewerMode, $candidateMode], true)) {
        return 1;
    }

    return 0;
}

function discovery_location_match_score(array $viewer, array $candidate): int
{
    $viewerCampus = discovery_normalize_text($viewer['campus'] ?? null);
    $candidateCampus = discovery_normalize_text($candidate['campus'] ?? null);
    if ($viewerCampus !== '' && $viewerCampus === $candidateCampus) {
        return 2;
    }

    $viewerCity = discovery_normalize_text($viewer['city'] ?? null);
    $candidateCity = discovery_normalize_text($candidate['city'] ?? null);
    if ($viewerCity !== '' && $viewerCity === $candidateCity) {
        return 1;
    }

    return 0;
}

function discovery_skill_fit_score(array $viewerCard, array $candidateCard): int
{
    $viewerOffered = array_map('intval', $viewerCard['offered_skills'] ?? []);
    $viewerWanted = array_map('intval', $viewerCard['wanted_skills'] ?? []);
    $candidateOffered = array_map('intval', $candidateCard['offered_skills'] ?? []);
    $candidateWanted = array_map('intval', $candidateCard['wanted_skills'] ?? []);

    return count(array_intersect($candidateOffered, $viewerWanted))
        + count(array_intersect($viewerOffered, $candidateWanted));
}

function discovery_collaboration_match_score(?string $viewerType, ?string $candidateType): int
{
    $viewerType = trim((string) $viewerType);
    $candidateType = trim((string) $candidateType);
    if ($viewerType === '' || $candidateType === '') {
        return 0;
    }
    if (in_array([$viewerType, $candidateType], [['mentor', 'mentee'], ['mentee', 'mentor']], true)) {
        return 2;
    }
    if ($viewerType === $candidateType && !in_array($viewerType, ['mentor', 'mentee'], true)) {
        return 1;
    }

    return 0;
}

function discovery_time_commitment_match_score(?string $viewerTime, ?string $candidateTime): int
{
    return $viewerTime !== null && $viewerTime !== '' && $viewerTime === $candidateTime ? 1 : 0;
}

/**
 * Pick the strongest card-to-card match for one viewer interest.
 * A tag or related interest is required; work mode, location, skills, and
 * collaboration context then refine the ranking.
 */
function discovery_interest_match(
    array $viewerCard,
    array $candidateCards,
    array $viewerProfile,
    array $candidate
): ?array {
    $best = null;

    foreach ($candidateCards as $candidateCard) {
        $sharedTags = discovery_shared_tags($viewerCard['tags'] ?? [], $candidateCard['tags'] ?? []);
        $interestScore = discovery_interest_match_score(
            $viewerCard['interest'] ?? null,
            $candidateCard['interest'] ?? null
        );

        // A person must be relevant to this Interest Map card before their
        // work mode or location can improve their position.
        if ($sharedTags === [] && $interestScore === 0) {
            continue;
        }

        $workModeScore = discovery_work_mode_match_score(
            $viewerCard['work_mode'] ?? $viewerProfile['work_mode'] ?? null,
            $candidateCard['work_mode'] ?? $candidate['work_mode'] ?? null
        );
        $locationScore = discovery_location_match_score($viewerProfile, $candidate);
        $skillScore = discovery_skill_fit_score($viewerCard, $candidateCard);
        $collaborationScore = discovery_collaboration_match_score(
            $viewerCard['collaboration_type'] ?? null,
            $candidateCard['collaboration_type'] ?? null
        );
        $timeScore = discovery_time_commitment_match_score(
            $viewerCard['time_commitment'] ?? null,
            $candidateCard['time_commitment'] ?? null
        );

        $rank = [
            $sharedTags === [] ? 0 : 1,
            count($sharedTags),
            $interestScore,
            $workModeScore,
            $locationScore,
            $skillScore,
            $collaborationScore,
            $timeScore,
        ];

        if ($best === null || discovery_rank_compare($rank, $best['rank']) > 0) {
            $signals = [];
            if ($sharedTags !== []) {
                $signals[] = 'Shared tag: ' . implode(', ', $sharedTags);
            }
            if ($interestScore > 0 && !empty($candidateCard['interest'])) {
                $signals[] = 'Related interest: ' . $candidateCard['interest'];
            }
            if ($workModeScore > 0) {
                $modeLabel = profile_option_label(PROFILE_WORK_MODES, $candidateCard['work_mode'] ?? $candidate['work_mode'] ?? null);
                $signals[] = ($workModeScore === 2 ? 'Same work mode: ' : 'Compatible work mode: ') . $modeLabel;
            }
            if ($locationScore === 2 && trim((string) ($candidate['campus'] ?? '')) !== '') {
                $signals[] = 'Same campus: ' . trim((string) $candidate['campus']);
            } elseif ($locationScore === 1 && trim((string) ($candidate['city'] ?? '')) !== '') {
                $signals[] = 'Same city: ' . trim((string) $candidate['city']);
            }
            if ($skillScore > 0) {
                $signals[] = 'Skill fit: ' . $skillScore . ' complementary ' . ($skillScore === 1 ? 'skill' : 'skills');
            }
            if ($collaborationScore > 0) {
                $signals[] = $collaborationScore === 2
                    ? 'Complementary collaboration roles'
                    : 'Same collaboration goal';
            }
            if ($timeScore > 0) {
                $signals[] = 'Same time commitment: '
                    . profile_option_label(PROFILE_TIME_COMMITMENTS, $candidateCard['time_commitment'] ?? null);
            }

            $best = [
                'rank' => $rank,
                'shared_tags' => $sharedTags,
                'interest' => (string) ($candidateCard['interest'] ?? ''),
                'project' => discovery_project_summary($candidateCard),
                'signals' => $signals,
            ];
        }
    }

    return $best;
}

/**
 * The title and tags of the Interest Map card a match came from, shown under
 * the person's name on Discover cards.
 *
 * @return array{title: string, tags: string[]}
 */
function discovery_project_summary(array $interestCard): array
{
    return [
        'title' => trim((string) ($interestCard['interest'] ?? '')),
        'tags' => array_values(array_filter(
            is_array($interestCard['tags'] ?? null) ? $interestCard['tags'] : [],
            'is_string'
        )),
    ];
}

function discovery_rank_compare(array $left, array $right): int
{
    foreach ($left as $index => $value) {
        if ($value === $right[$index]) {
            continue;
        }

        return $value > $right[$index] ? 1 : -1;
    }

    return 0;
}

/**
 * Build one ranked result section for every Interest Map card owned by the viewer.
 * Each section reveals ten profiles at a time.
 *
 * @param array<int, int> $morePages
 * @return array<int, array<string, mixed>>
 */
function personalized_discovery_sections(
    PDO $pdo,
    int $viewerId,
    array $candidates,
    array $morePages = []
): array {
    $viewerProfile = find_profile($pdo, $viewerId);
    $viewerCards = find_profile_interest_cards($pdo, $viewerId);
    if ($viewerProfile === null || $viewerCards === []) {
        return [];
    }

    $matchesBySection = array_fill(0, count($viewerCards), []);
    $candidateCardsById = [];
    $relatedCandidates = [];

    foreach ($candidates as $candidate) {
        $candidateId = (int) $candidate['user_id'];
        $candidateCards = find_profile_interest_cards($pdo, $candidateId);
        $candidateCardsById[$candidateId] = $candidateCards;

        foreach ($viewerCards as $sectionIndex => $viewerCard) {
            $match = discovery_interest_match($viewerCard, $candidateCards, $viewerProfile, $candidate);
            if ($match === null) {
                continue;
            }

            $matchesBySection[$sectionIndex][$candidateId] = $match;
            $relatedCandidates[$candidateId] = $candidate;
        }
    }

    $enrichedCandidates = discovery_card_data(
        $pdo,
        $viewerId,
        array_values($relatedCandidates),
        $candidateCardsById
    );
    $enrichedById = [];
    foreach ($enrichedCandidates as $candidate) {
        $enrichedById[(int) $candidate['user_id']] = $candidate;
    }

    $sections = [];
    foreach ($viewerCards as $sectionIndex => $viewerCard) {
        $sectionMatches = $matchesBySection[$sectionIndex];
        $rankedCandidates = [];
        foreach ($sectionMatches as $candidateId => $match) {
            if (!isset($enrichedById[$candidateId])) {
                continue;
            }
            $candidate = $enrichedById[$candidateId];
            $candidate['discovery_match'] = $match;
            $rankedCandidates[] = $candidate;
        }

        usort($rankedCandidates, static function (array $left, array $right): int {
            $rankComparison = discovery_rank_compare(
                $right['discovery_match']['rank'],
                $left['discovery_match']['rank']
            );
            if ($rankComparison !== 0) {
                return $rankComparison;
            }

            $nameComparison = strcasecmp((string) $left['display_name'], (string) $right['display_name']);
            return $nameComparison !== 0
                ? $nameComparison
                : ((int) $left['user_id'] <=> (int) $right['user_id']);
        });

        $page = $morePages[$sectionIndex] ?? 1;
        $visibleCount = DISCOVERY_PAGE_SIZE * $page;
        $sections[] = [
            'interest' => (string) ($viewerCard['interest'] ?? ''),
            'tags' => is_array($viewerCard['tags'] ?? null) ? $viewerCard['tags'] : [],
            'cards' => array_slice($rankedCandidates, 0, $visibleCount),
            'page' => $page,
            'has_more' => count($rankedCandidates) > $visibleCount,
            'total' => count($rankedCandidates),
        ];
    }

    return $sections;
}

/**
 * The tags other active members use most, so new users can pick ones that
 * already have matches. Each entry counts distinct people.
 *
 * @return array{tags: array<int, array{label: string, count: int}>}
 */
function discovery_popular_suggestions(PDO $pdo, int $viewerId, int $limit = 8): array
{
    $statement = $pdo->prepare(
        'SELECT p.user_id
         FROM profiles p
         INNER JOIN users u ON u.id = p.user_id
         WHERE u.is_active = 1 AND p.user_id <> :viewer'
    );
    $statement->execute(['viewer' => $viewerId]);

    $counts = ['tags' => []];
    $labels = ['tags' => []];

    foreach ($statement->fetchAll(PDO::FETCH_COLUMN) as $userId) {
        $seen = ['tags' => []];
        foreach (find_profile_interest_cards($pdo, (int) $userId) as $card) {
            $values = ['tags' => $card['tags'] ?? []];
            foreach ($values as $kind => $list) {
                foreach ($list as $value) {
                    $key = is_string($value) ? discovery_normalize_text($value) : '';
                    if ($key === '' || isset($seen[$kind][$key])) {
                        continue;
                    }
                    $seen[$kind][$key] = true;
                    $counts[$kind][$key] = ($counts[$kind][$key] ?? 0) + 1;
                    $labels[$kind][$key] ??= trim($value);
                }
            }
        }
    }

    $result = [];
    foreach ($counts as $kind => $kindCounts) {
        uksort($kindCounts, static fn (string $left, string $right): int => ($kindCounts[$right] <=> $kindCounts[$left]) ?: strcmp($left, $right));
        $result[$kind] = [];
        foreach (array_slice($kindCounts, 0, $limit, true) as $key => $count) {
            $result[$kind][] = ['label' => $labels[$kind][$key], 'count' => $count];
        }
    }

    return $result;
}

/**
 * Build the "Discover new interests" grid and, when a category is chosen,
 * the people whose Interest Map cards fall into it.
 *
 * Candidates are the same filtered profiles used for the interest groups,
 * so the viewer and accepted connections are already excluded.
 *
 * @return array{
 *     counts: array<string, int>,
 *     selected: array<string, mixed>|null
 * }
 */
function discovery_category_browse(
    PDO $pdo,
    int $viewerId,
    array $candidates,
    ?string $selectedCategory,
    int $page = 1
): array {
    $counts = array_fill_keys(array_keys(INTEREST_CATEGORIES), 0);
    $cardsById = [];
    $selectedMatches = [];

    foreach ($candidates as $candidate) {
        $candidateId = (int) $candidate['user_id'];
        $interestCards = find_profile_interest_cards($pdo, $candidateId);
        $cardsById[$candidateId] = $interestCards;

        foreach (interest_categories_for_cards($interestCards) as $categoryKey => $labels) {
            $counts[$categoryKey]++;
            if ($categoryKey === $selectedCategory) {
                $selectedMatches[$candidateId] = ['candidate' => $candidate, 'labels' => $labels];
            }
        }
    }

    if ($selectedCategory === null || !is_interest_category($selectedCategory)) {
        return ['counts' => $counts, 'selected' => null];
    }

    // Show the people with the most matching interests and tags first.
    uasort($selectedMatches, static function (array $left, array $right): int {
        $countComparison = count($right['labels']) <=> count($left['labels']);
        if ($countComparison !== 0) {
            return $countComparison;
        }

        return strcasecmp((string) $left['candidate']['display_name'], (string) $right['candidate']['display_name'])
            ?: ((int) $left['candidate']['user_id'] <=> (int) $right['candidate']['user_id']);
    });

    $total = count($selectedMatches);
    $visibleCount = DISCOVERY_PAGE_SIZE * $page;
    $visibleMatches = array_slice($selectedMatches, 0, $visibleCount, true);
    $cards = discovery_card_data(
        $pdo,
        $viewerId,
        array_values(array_column($visibleMatches, 'candidate')),
        $cardsById
    );

    foreach ($cards as &$card) {
        $labels = $visibleMatches[(int) $card['user_id']]['labels'] ?? [];
        // Show the first of their projects that belongs to this category.
        $project = null;
        foreach ($cardsById[(int) $card['user_id']] ?? [] as $interestCard) {
            if (array_key_exists($selectedCategory, interest_categories_for_cards([$interestCard]))) {
                $project = discovery_project_summary($interestCard);
                break;
            }
        }
        $card['discovery_match'] = [
            'project' => $project,
            'signals' => $labels === [] ? [] : ['Into: ' . implode(', ', $labels)],
        ];
    }
    unset($card);

    return [
        'counts' => $counts,
        'selected' => [
            'key' => $selectedCategory,
            'label' => INTEREST_CATEGORIES[$selectedCategory]['label'],
            'cards' => $cards,
            'page' => $page,
            'has_more' => $total > $visibleCount,
            'total' => $total,
        ],
    ];
}

/**
 * Read ?category= and ?category_page= from the query string.
 *
 * @return array{0: string|null, 1: int}
 */
function validate_discovery_category(array $input): array
{
    $category = $input['category'] ?? null;
    if (!is_string($category) || !is_interest_category($category)) {
        return [null, 1];
    }

    $page = filter_var(
        $input['category_page'] ?? 1,
        FILTER_VALIDATE_INT,
        ['options' => ['min_range' => 1, 'max_range' => 100]]
    );

    return [$category, $page === false ? 1 : $page];
}

function discovery_card_data(
    PDO $pdo,
    int $viewerId,
    array $candidates,
    array $interestCardsByUserId = []
): array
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
        $interestCards = array_key_exists($id, $interestCardsByUserId)
            ? $interestCardsByUserId[$id]
            : find_profile_interest_cards($pdo, $id);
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

/** The label for saved profiles that are not in any group yet. */
const SAVED_OTHER_GROUP_LABEL = 'Other saved profiles';
const SAVED_MAX_GROUPS_PER_PROFILE = 10;
const SAVED_GROUP_MAX_LENGTH = 100;

/**
 * Tidy group names sent with Save or Move: trim, collapse spaces, drop empty,
 * duplicate, too-long or reserved names. Group names are private to the saver.
 *
 * @return array{0: string[], 1: string|null} The clean labels and an error, if any.
 */
function clean_saved_group_labels($submitted): array
{
    if ($submitted === null || $submitted === '' || $submitted === []) {
        return [[], null];
    }
    if (!is_array($submitted)) {
        return [[], 'Those groups are not valid.'];
    }

    $labels = [];
    foreach ($submitted as $label) {
        if (!is_string($label)) {
            return [[], 'Those groups are not valid.'];
        }
        $label = trim(preg_replace('/\s+/u', ' ', $label) ?? '');
        if ($label === '') {
            continue;
        }
        if (profile_text_length($label) > SAVED_GROUP_MAX_LENGTH) {
            return [[], 'Group names must be ' . SAVED_GROUP_MAX_LENGTH . ' characters or fewer.'];
        }
        if (preg_match('/[\p{Cc}\p{Cf}]/u', $label) === 1 || strcasecmp($label, SAVED_OTHER_GROUP_LABEL) === 0) {
            return [[], 'Please choose a different group name.'];
        }
        $labels[function_exists('mb_strtolower') ? mb_strtolower($label) : strtolower($label)] = $label;
    }

    if (count($labels) > SAVED_MAX_GROUPS_PER_PROFILE) {
        return [[], 'Choose at most ' . SAVED_MAX_GROUPS_PER_PROFILE . ' groups.'];
    }

    return [array_values($labels), null];
}

/**
 * Groups a saved profile can go in: the viewer's interest cards, then any
 * group names the viewer has made.
 *
 * @return string[]
 */
function saved_group_choices(PDO $pdo, int $viewerId): array
{
    $choices = [];
    foreach (find_profile_interest_cards($pdo, $viewerId) as $card) {
        $choices[] = trim((string) ($card['interest'] ?? ''));
    }
    $choices = array_merge($choices, list_saved_group_labels($pdo, $viewerId));

    return array_values(array_unique(array_filter($choices, static fn (string $choice): bool => $choice !== '')));
}

/**
 * Group saved profiles by the projects they were saved for. Someone saved for
 * two projects appears in both. Profiles with no group go under the viewer's
 * interest they match best, or "Other saved profiles".
 *
 * @param array<int, array<string, mixed>> $cards Saved profiles from discovery_card_data().
 * @return array<int, array{label: string, cards: array<int, array<string, mixed>>, is_other: bool, is_interest: bool}>
 */
function group_saved_profiles(PDO $pdo, int $viewerId, array $cards): array
{
    $otherLabel = SAVED_OTHER_GROUP_LABEL;
    $viewerProfile = find_profile($pdo, $viewerId) ?? [];
    $viewerCards = find_profile_interest_cards($pdo, $viewerId);

    // Group order: your interests in Interest Map order, then your own groups A-Z, then Other.
    $order = [];
    foreach ($viewerCards as $viewerCard) {
        $order[] = trim((string) ($viewerCard['interest'] ?? ''));
    }

    $groups = [];
    foreach ($cards as $card) {
        $labels = is_array($card['saved_groups'] ?? null) ? $card['saved_groups'] : [];

        if ($labels === []) {
            $best = null;
            foreach ($viewerCards as $viewerCard) {
                $match = discovery_interest_match($viewerCard, $card['interest_cards'] ?? [], $viewerProfile, $card);
                if ($match !== null && ($best === null || discovery_rank_compare($match['rank'], $best['rank']) > 0)) {
                    $best = ['rank' => $match['rank'], 'label' => trim((string) ($viewerCard['interest'] ?? ''))];
                }
            }
            $labels = [$best['label'] ?? $otherLabel];
        }

        foreach ($labels as $label) {
            $groups[(string) $label][] = $card;
        }
    }

    // Labels that look like numbers become integer keys, so compare them as strings.
    uksort($groups, static function ($left, $right) use ($order, $otherLabel): int {
        $left = (string) $left;
        $right = (string) $right;
        $rank = static function (string $label) use ($order, $otherLabel): int {
            if ($label === $otherLabel) {
                return PHP_INT_MAX;
            }
            $position = array_search($label, $order, true);
            return $position === false ? count($order) : (int) $position;
        };

        return $rank($left) <=> $rank($right) ?: strcasecmp($left, $right);
    });

    // Inside a folder named after one of your interests, rank and explain people
    // exactly as Discover does for that interest. Other folders show each
    // person's first project.
    $viewerCardsByTitle = [];
    foreach ($viewerCards as $viewerCard) {
        $viewerCardsByTitle[trim((string) ($viewerCard['interest'] ?? ''))] = $viewerCard;
    }

    $result = [];
    foreach ($groups as $label => $groupCards) {
        $label = (string) $label;
        $viewerCard = $viewerCardsByTitle[$label] ?? null;

        foreach ($groupCards as &$groupCard) {
            $match = $viewerCard !== null
                ? discovery_interest_match($viewerCard, $groupCard['interest_cards'] ?? [], $viewerProfile, $groupCard)
                : null;
            $firstCard = ($groupCard['interest_cards'] ?? [])[0] ?? null;
            $groupCard['discovery_match'] = $match ?? [
                'rank' => [],
                'project' => is_array($firstCard) ? discovery_project_summary($firstCard) : null,
                'signals' => [],
            ];
        }
        unset($groupCard);

        if ($viewerCard !== null) {
            usort($groupCards, static function (array $left, array $right): int {
                $leftRank = $left['discovery_match']['rank'];
                $rightRank = $right['discovery_match']['rank'];
                if ($leftRank === [] || $rightRank === []) {
                    $comparison = ($rightRank === [] ? 0 : 1) <=> ($leftRank === [] ? 0 : 1);
                } else {
                    $comparison = discovery_rank_compare($rightRank, $leftRank);
                }

                return $comparison ?: strcasecmp((string) $left['display_name'], (string) $right['display_name']);
            });
        }

        $result[] = [
            'label' => $label,
            'cards' => $groupCards,
            'is_other' => $label === $otherLabel,
            'is_interest' => $viewerCard !== null,
        ];
    }

    return $result;
}

/*
 * Keyword search at the top of Discover. It works without an Interest card:
 * people are matched on their Interest card tags first, then the card titles,
 * and can be narrowed to one city or school.
 */
const DISCOVER_SEARCH_MAX_LENGTH = 100;

/**
 * Read ?q= and ?search_page= from the query string.
 *
 * @return array{q: string, page: int}
 */
function validate_discover_search(array $input): array
{
    $query = is_string($input['q'] ?? null) ? trim(preg_replace('/\s+/u', ' ', $input['q']) ?? '') : '';
    if (profile_text_length($query) > DISCOVER_SEARCH_MAX_LENGTH) {
        $query = function_exists('mb_substr') ? mb_substr($query, 0, DISCOVER_SEARCH_MAX_LENGTH) : substr($query, 0, DISCOVER_SEARCH_MAX_LENGTH);
    }


    $page = filter_var($input['search_page'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 100]]);

    return ['q' => $query, 'page' => $page === false ? 1 : $page];
}

/** Do two search words match? Exact, or one starts with the other ("game" / "games"). */
function discover_search_words_match(string $left, string $right): bool
{
    if ($left === $right) {
        return true;
    }
    $shorter = min(profile_text_length($left), profile_text_length($right));

    return $shorter >= 4 && (str_starts_with($left, $right) || str_starts_with($right, $left));
}

/**
 * How well one Interest card matches the keyword. Tags count before the title.
 *
 * @return array{rank: int[], tags: string[], title: bool}|null Null when nothing matches.
 */
function discover_search_card_match(array $card, string $query): ?array
{
    $queryText = discovery_normalize_text($query);
    if ($queryText === '') {
        return null;
    }
    $queryWords = discovery_text_tokens($query) ?: [$queryText];
    $allowContains = profile_text_length($queryText) >= 3;

    $matchedTags = [];
    $exactTag = false;
    foreach ($card['tags'] ?? [] as $tag) {
        if (!is_string($tag)) {
            continue;
        }
        $tagText = discovery_normalize_text($tag);
        if ($tagText === '') {
            continue;
        }

        $matches = $tagText === $queryText
            || ($allowContains && (str_contains($tagText, $queryText)
                || (profile_text_length($tagText) >= 3 && str_contains($queryText, $tagText))));
        if (!$matches) {
            foreach (discovery_text_tokens($tag) ?: [$tagText] as $tagWord) {
                foreach ($queryWords as $queryWord) {
                    if (discover_search_words_match($tagWord, $queryWord)) {
                        $matches = true;
                        break 2;
                    }
                }
            }
        }

        if ($matches) {
            $matchedTags[] = trim($tag);
            $exactTag = $exactTag || $tagText === $queryText;
        }
    }

    $titleText = discovery_normalize_text($card['interest'] ?? '');
    $titleContains = $allowContains && $titleText !== '' && str_contains($titleText, $queryText);
    $titleWordHits = 0;
    foreach ($queryWords as $queryWord) {
        foreach (discovery_text_tokens($card['interest'] ?? '') as $titleWord) {
            if (discover_search_words_match($titleWord, $queryWord)) {
                $titleWordHits++;
                break;
            }
        }
    }

    if ($matchedTags === [] && !$titleContains && $titleWordHits === 0) {
        return null;
    }

    return [
        // Tags first (any, exact, how many), then the title (whole phrase, words).
        'rank' => [$matchedTags === [] ? 0 : 1, $exactTag ? 1 : 0, count($matchedTags), $titleContains ? 1 : 0, $titleWordHits],
        'tags' => $matchedTags,
        'title' => $titleContains || $titleWordHits > 0,
    ];
}

/**
 * Run the keyword search. Returns null when there is no keyword.
 *
 * @param array{q: string, page: int} $search From validate_discover_search().
 * @param array<string, mixed> $filters The Filters panel (campus or city, skill, ...).
 * @return array{cards: array, total: int, page: int, has_more: bool}|null
 */
function discover_keyword_search(PDO $pdo, int $viewerId, array $search, array $filters = []): ?array
{
    if ($search['q'] === '') {
        return null;
    }

    $found = [];
    $cardsById = [];
    foreach (search_discovery_profiles($pdo, $viewerId, $filters, true) as $candidate) {
        $candidateId = (int) $candidate['user_id'];
        $interestCards = find_profile_interest_cards($pdo, $candidateId);

        $best = null;
        foreach ($interestCards as $interestCard) {
            $match = discover_search_card_match($interestCard, $search['q']);
            if ($match !== null && ($best === null || discovery_rank_compare($match['rank'], $best['match']['rank']) > 0)) {
                $best = ['card' => $interestCard, 'match' => $match];
            }
        }
        if ($best !== null) {
            $cardsById[$candidateId] = $interestCards;
            $found[$candidateId] = ['candidate' => $candidate] + $best;
        }
    }

    uasort($found, static function (array $left, array $right): int {
        return discovery_rank_compare($right['match']['rank'], $left['match']['rank'])
            ?: strcasecmp((string) $left['candidate']['display_name'], (string) $right['candidate']['display_name'])
            ?: ((int) $left['candidate']['user_id'] <=> (int) $right['candidate']['user_id']);
    });

    $total = count($found);
    $visible = array_slice($found, 0, DISCOVERY_PAGE_SIZE * $search['page'], true);
    $cards = discovery_card_data($pdo, $viewerId, array_values(array_column($visible, 'candidate')), $cardsById);

    foreach ($cards as &$card) {
        $result = $visible[(int) $card['user_id']];
        $signals = [];
        if ($result['match']['tags'] !== []) {
            $signals[] = 'Matching tag: ' . implode(', ', $result['match']['tags']);
        }
        if ($result['match']['title']) {
            $signals[] = 'Project title matches “' . $search['q'] . '”';
        }
        $card['discovery_match'] = [
            'project' => discovery_project_summary($result['card']),
            'signals' => $signals,
        ];
    }
    unset($card);

    return [
        'cards' => $cards,
        'total' => $total,
        'page' => $search['page'],
        'has_more' => $total > count($visible),
    ];
}

/**
 * Accent colours for the viewer's interests, in Interest Map order: the same
 * six colours as the Discover category tiles. An interest keeps its colour on
 * Discover, in Saved profiles and in the dashboard's Top matches.
 */
const INTEREST_ACCENT_COLOURS = ['var(--color-accent)', 'var(--color-primary)', '#2ba86b', '#d99a1b', '#e0527a', '#1b9aaa'];

function interest_accent_colour(int $index): string
{
    return INTEREST_ACCENT_COLOURS[$index % count(INTEREST_ACCENT_COLOURS)];
}

/**
 * Colour for each Saved profiles folder: an interest uses its own accent,
 * groups the viewer named take the next colours, and "Other" is grey.
 *
 * @param array<int, array{label: string, is_other: bool}> $savedGroups
 * @return array<string, string> Folder label => CSS colour.
 */
function saved_folder_colours(PDO $pdo, int $viewerId, array $savedGroups): array
{
    $interestIndex = [];
    foreach (find_profile_interest_cards($pdo, $viewerId) as $index => $card) {
        $interestIndex[trim((string) ($card['interest'] ?? ''))] ??= $index;
    }

    $colours = [];
    $nextIndex = count($interestIndex);
    foreach ($savedGroups as $group) {
        $label = $group['label'];
        if ($group['is_other']) {
            $colours[$label] = 'var(--color-muted)';
        } elseif (isset($interestIndex[$label])) {
            $colours[$label] = interest_accent_colour($interestIndex[$label]);
        } else {
            $colours[$label] = interest_accent_colour($nextIndex++);
        }
    }

    return $colours;
}
