<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/../repositories/discovery_repository.php';
require_once __DIR__ . '/../repositories/user_repository.php';
require_once __DIR__ . '/../repositories/profile_repository.php';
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
