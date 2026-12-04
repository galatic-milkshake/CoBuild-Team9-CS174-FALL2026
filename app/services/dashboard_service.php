<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Gathers what the dashboard shows: counts for the greeting, items that need
// the user's attention, their best matches, and how complete the profile is.
require_once __DIR__ . '/../repositories/profile_repository.php';
require_once __DIR__ . '/../repositories/connection_repository.php';
require_once __DIR__ . '/../repositories/message_repository.php';
require_once __DIR__ . '/../repositories/saved_profile_repository.php';
require_once __DIR__ . '/../repositories/discovery_repository.php';
require_once __DIR__ . '/discovery_service.php';

const DASHBOARD_TOP_MATCH_LIMIT = 4;

/**
 * @return array<string, mixed>
 */
function build_dashboard(PDO $pdo, int $userId, array $profile): array
{
    $interestCards = find_profile_interest_cards($pdo, $userId);
    $incomingRequests = list_incoming_connection_requests($pdo, $userId);
    $unreadConversations = list_unread_conversations($pdo, $userId);

    return [
        'counts' => [
            'connections' => count(list_accepted_connections($pdo, $userId)),
            'saved' => count(list_saved_profiles($pdo, $userId)),
            'requests' => count($incomingRequests),
            'unread' => array_sum(array_map(
                static fn (array $conversation): int => (int) $conversation['unread_count'],
                $unreadConversations
            )),
        ],
        'incoming_requests' => $incomingRequests,
        'unread_conversations' => $unreadConversations,
        'top_matches' => dashboard_top_matches($pdo, $userId),
        'has_interest_map' => $interestCards !== [],
        'checklist' => dashboard_profile_checklist($profile, $interestCards),
    ];
}

/**
 * The strongest Interest Map matches across all of the user's interests.
 * Each person appears once, under the interest they match best.
 *
 * @return array<int, array<string, mixed>>
 */
function dashboard_top_matches(PDO $pdo, int $userId, int $limit = DASHBOARD_TOP_MATCH_LIMIT): array
{
    $candidates = search_discovery_profiles($pdo, $userId, []);
    $sections = personalized_discovery_sections($pdo, $userId, $candidates);

    $bestById = [];
    // Sections follow Interest Map order, so a section's index picks its accent colour.
    foreach ($sections as $sectionIndex => $section) {
        foreach ($section['cards'] as $card) {
            $id = (int) $card['user_id'];
            $card['matched_interest'] = $section['interest'];
            $card['matched_colour'] = interest_accent_colour($sectionIndex);
            if (
                !isset($bestById[$id])
                || discovery_rank_compare($card['discovery_match']['rank'], $bestById[$id]['discovery_match']['rank']) > 0
            ) {
                $bestById[$id] = $card;
            }
        }
    }

    $matches = array_values($bestById);
    usort($matches, static function (array $left, array $right): int {
        return discovery_rank_compare($right['discovery_match']['rank'], $left['discovery_match']['rank'])
            ?: strcasecmp((string) $left['display_name'], (string) $right['display_name']);
    });

    return array_slice($matches, 0, $limit);
}

/**
 * Profile pieces that help other students find and trust the user.
 *
 * @param array<int, array<string, mixed>> $interestCards
 * @return array<int, array{label: string, done: bool, href: string, hint: string}>
 */
function dashboard_profile_checklist(array $profile, array $interestCards): array
{
    $filled = static fn (?string $value): bool => $value !== null && trim($value) !== '';
    $anyCard = static fn (callable $test): bool => array_filter($interestCards, $test) !== [];

    return [
        [
            'label' => 'Add a headline',
            'done' => $filled($profile['headline'] ?? null),
            'href' => 'edit-profile.php#headline',
            'hint' => 'One line that says who you are.',
        ],
        [
            'label' => 'Describe your background',
            'done' => $filled($profile['background'] ?? null),
            'href' => 'edit-profile.php#background',
            'hint' => 'Education, experience and past projects.',
        ],
        [
            'label' => 'Add your campus or city',
            'done' => $filled($profile['campus'] ?? null) || $filled($profile['city'] ?? null),
            'href' => 'edit-profile.php#campus',
            'hint' => 'Helps people nearby find you.',
        ],
        [
            'label' => 'Add a way to contact you',
            'done' => $filled($profile['contact_email'] ?? null) || $filled($profile['contact_link'] ?? null),
            'href' => 'edit-profile.php#contact_email',
            'hint' => 'An email or a website link.',
        ],
        [
            'label' => 'Add an interest',
            'done' => $interestCards !== [],
            'href' => 'interest-map.php?new=1',
            'hint' => 'Interests power your matches.',
        ],
        [
            'label' => 'Tag your interests',
            'done' => $anyCard(static fn (array $card): bool => ($card['tags'] ?? []) !== []),
            'href' => 'interest-map.php',
            'hint' => 'Shared tags rank matches highest.',
        ],
        [
            'label' => 'Give an interest a mission',
            'done' => $anyCard(static fn (array $card): bool => $filled($card['mission'] ?? null)),
            'href' => 'interest-map.php',
            'hint' => 'Say what you want to build for it.',
        ],
        [
            'label' => 'List skills you offer',
            'done' => $anyCard(static fn (array $card): bool => ($card['offered_skills'] ?? []) !== []),
            'href' => 'interest-map.php',
            'hint' => 'So people know what you bring.',
        ],
    ];
}
