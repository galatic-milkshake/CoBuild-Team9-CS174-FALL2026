<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Validates profile form input and decides who may see contact details.
require_once __DIR__ . '/../repositories/profile_repository.php';
require_once __DIR__ . '/profile_photo_service.php';

const PROFILE_COLLABORATION_TYPES = [
    'cofounder' => 'Co-founder',
    'project_partner' => 'Project partner',
    'study_partner' => 'Study partner',
    'mentor' => 'Mentor',
    'mentee' => 'Mentee',
];

const PROFILE_TIME_COMMITMENTS = [
    'under_5' => 'Under 5 hours a week',
    '5_to_10' => '5–10 hours a week',
    '10_to_20' => '10–20 hours a week',
    'over_20' => 'Over 20 hours a week',
];

const PROFILE_WORK_MODES = [
    'remote' => 'Remote',
    'in_person' => 'In person',
    'hybrid' => 'Hybrid',
];

const PROFILE_CONTACT_VISIBILITIES = [
    'public' => 'Any signed-in member',
    'connections' => 'Only my accepted connections',
    'private' => 'Only me',
];

// The most skills (per type) or interests one profile may select.
const PROFILE_MAX_TAGS = 10;
const PROFILE_MAX_INTEREST_CARDS = 10;
const PROFILE_MAX_INTEREST_LENGTH = 50;
const PROFILE_MAX_TAG_LENGTH = 40;
const PROFILE_MAX_SKILL_LENGTH = 50;

/**
 * Sends a signed-in user without a profile to the profile form.
 *
 * New accounts must fill in the required profile fields before using the
 * rest of the site. Interests stay optional.
 */
function require_completed_profile(PDO $pdo, int $userId): void
{
    if (find_profile($pdo, $userId) !== null) {
        return;
    }

    set_flash_message('info', 'Please complete your profile to continue.');
    redirect_to('edit-profile.php');
}

/**
 * Returns the display label for a stored option value, or '' when unset.
 */
function profile_option_label(array $options, ?string $value): string
{
    return $value !== null && isset($options[$value]) ? $options[$value] : '';
}

function profile_text_length(string $value): int
{
    return function_exists('mb_strlen') ? mb_strlen($value) : strlen($value);
}

function profile_normalize_text_key(string $value): string
{
    $value = preg_replace('/\s+/u', ' ', trim($value)) ?? trim($value);

    return function_exists('mb_strtolower') ? mb_strtolower($value) : strtolower($value);
}

/**
 * Validates and normalizes the edit-profile form.
 *
 * @param array<string, mixed> $input           Raw request data, normally $_POST.
 * @param array<int, string>   $skillOptions    Valid skills (id => name).
 * @param array<int, string>   $interestOptions Valid interests (id => name).
 * @return array{
 *     data: array<string, string|null>,
 *     offered_skill_ids: int[],
 *     wanted_skill_ids: int[],
 *     interest_ids: int[],
 *     interest_cards: array<int, array<string, mixed>>|null,
 *     errors: string[]
 * }
 */
function validate_profile_input(array $input, array $skillOptions, array $interestOptions): array
{
    $errors = [];
    $data = [];

    foreach (PROFILE_EDITABLE_COLUMNS as $column) {
        $value = $input[$column] ?? '';
        $data[$column] = is_string($value) ? trim($value) : '';
    }

    // Required field.
    $errors = array_merge($errors, validate_required_string($data['display_name'], 'Display name', 100));

    // Optional free-text fields and their maximum lengths.
    $textLimits = [
        'headline' => ['Headline', 160],
        'background' => ['Background', 2000],
        'availability' => ['Availability', 255],
        'working_preferences' => ['Working preferences', 2000],
        'campus' => ['Campus', 100],
        'city' => ['City', 100],
    ];

    foreach ($textLimits as $column => [$label, $maxLength]) {
        if (profile_text_length($data[$column]) > $maxLength) {
            $errors[] = "{$label} must be {$maxLength} characters or fewer.";
        }
    }

    // Fields limited to a fixed list of choices. An empty value means "not specified".
    $choiceFields = [
        'collaboration_type' => ['collaboration type', PROFILE_COLLABORATION_TYPES],
        'time_commitment' => ['time commitment', PROFILE_TIME_COMMITMENTS],
        'work_mode' => ['work mode', PROFILE_WORK_MODES],
    ];

    foreach ($choiceFields as $column => [$label, $options]) {
        if ($data[$column] !== '' && !array_key_exists($data[$column], $options)) {
            $errors[] = "Please choose a valid {$label}.";
        }
    }

    if (!array_key_exists($data['contact_visibility'], PROFILE_CONTACT_VISIBILITIES)) {
        $errors[] = 'Please choose who can see your contact details.';
    }

    // Contact details.
    if ($data['contact_email'] !== '') {
        $errors = array_merge(
            $errors,
            validate_email_address($data['contact_email'], 'Contact email')
        );

        if (strlen($data['contact_email']) > 255) {
            $errors[] = 'Contact email must be 255 characters or fewer.';
        }
    }

    if ($data['contact_link'] !== '' && !is_safe_web_link($data['contact_link'])) {
        $errors[] = 'Contact link must be a full web address starting with http:// or https://.';
    }

    $hasInterestCards = array_key_exists('interest_cards', $input);
    $interestCards = null;

    if ($hasInterestCards) {
        [$interestCards, $interestCardErrors] = parse_interest_cards($input['interest_cards'], $skillOptions);
        $errors = array_merge($errors, $interestCardErrors);

        // Keep the legacy profile-level columns synchronized with the first
        // card so existing discovery and compatibility code remains useful.
        $firstCard = $interestCards[0] ?? null;
        foreach (['collaboration_type', 'time_commitment', 'availability', 'work_mode', 'working_preferences'] as $field) {
            $data[$field] = $firstCard[$field] ?? null;
        }
    }

    // Legacy forms submit skills and interests as lists of IDs. The new editor
    // stores them inside interest cards and the repository aggregates them.
    [$offeredSkillIds, $offeredError] = parse_option_ids($input['offered_skills'] ?? [], $skillOptions, 'skills you offer');
    [$wantedSkillIds, $wantedError] = parse_option_ids($input['wanted_skills'] ?? [], $skillOptions, 'skills you are looking for');
    [$interestIds, $interestError] = parse_option_ids($input['interests'] ?? [], $interestOptions, 'interests');

    foreach ([$offeredError, $wantedError, $interestError] as $error) {
        if ($error !== null) {
            $errors[] = $error;
        }
    }

    // Store empty optional fields as NULL.
    foreach ($data as $column => $value) {
        if ($value === '' && $column !== 'display_name') {
            $data[$column] = null;
        }
    }

    return [
        'data' => $data,
        'offered_skill_ids' => $offeredSkillIds,
        'wanted_skill_ids' => $wantedSkillIds,
        'interest_ids' => $interestIds,
        'interest_cards' => $interestCards,
        'errors' => $errors,
    ];
}

/**
 * Normalize user-created skill names before they are added to the skills table.
 *
 * @return array{0: array<int, array<string, mixed>>, 1: string[], 2: string[]}
 */
function normalize_custom_interest_skills($submitted): array
{
    if (!is_array($submitted)) {
        return [[], [], ['The interest map cards are not valid.']];
    }

    $normalized = $submitted;
    $skillNames = [];
    $errors = [];

    foreach ($submitted as $index => $rawCard) {
        if (!is_array($rawCard)) {
            continue;
        }

        $cardNumber = is_numeric($index) ? (int) $index + 1 : count($skillNames) + 1;
        foreach ([
            'custom_offered_skills' => 'custom skills you offer',
            'custom_wanted_skills' => 'custom skills you are looking for',
        ] as $field => $label) {
            [$names, $error] = parse_text_list(
                $rawCard[$field] ?? [],
                $label,
                PROFILE_MAX_TAGS,
                PROFILE_MAX_SKILL_LENGTH
            );
            if ($error !== null) {
                $errors[] = "Interest card {$cardNumber}: {$error}";
                continue 2;
            }

            $normalized[$index][$field] = $names;
            foreach ($names as $name) {
                $skillNames[profile_normalize_text_key($name)] = $name;
            }
        }
    }

    return [$normalized, array_values($skillNames), $errors];
}

/**
 * Convert custom skill names into the same IDs used by the checkbox choices.
 *
 * @param array<int, array<string, mixed>> $submitted
 * @param array<string, int> $skillIdsByName
 * @return array<int, array<string, mixed>>
 */
function merge_custom_interest_skill_ids(array $submitted, array $skillIdsByName): array
{
    $normalized = $submitted;

    foreach ($normalized as $index => $rawCard) {
        if (!is_array($rawCard)) {
            continue;
        }

        foreach ([
            'custom_offered_skills' => 'offered_skills',
            'custom_wanted_skills' => 'wanted_skills',
        ] as $customField => $skillField) {
            $ids = is_array($rawCard[$skillField] ?? null) ? $rawCard[$skillField] : [];
            foreach (($rawCard[$customField] ?? []) as $name) {
                if (!is_string($name)) {
                    continue;
                }
                $key = profile_normalize_text_key($name);
                if (isset($skillIdsByName[$key])) {
                    $ids[] = (string) $skillIdsByName[$key];
                }
            }
            $normalized[$index][$skillField] = $ids;
            unset($normalized[$index][$customField]);
        }
    }

    return $normalized;
}

/**
 * Validate the repeatable Interest Map cards submitted by the editor.
 *
 * @return array{0: array<int, array<string, mixed>>, 1: string[]}
 */
function parse_interest_cards($submitted, array $skillOptions): array
{
    if (!is_array($submitted)) {
        return [[], ['The interest map cards are not valid.']];
    }

    if (count($submitted) > PROFILE_MAX_INTEREST_CARDS) {
        return [[], ['Please add at most ' . PROFILE_MAX_INTEREST_CARDS . ' interests.']];
    }

    $cards = [];
    $errors = [];

    foreach ($submitted as $index => $rawCard) {
        if (!is_array($rawCard)) {
            $errors[] = 'One of the interest cards is not valid.';
            continue;
        }

        $interest = isset($rawCard['interest']) && is_string($rawCard['interest'])
            ? trim($rawCard['interest'])
            : '';
        $tagsInput = $rawCard['tags'] ?? [];
        $hasOtherValues = $interest !== ''
            || trim((string) (is_string($rawCard['mission'] ?? null) ? $rawCard['mission'] : '')) !== ''
            || trim((string) (is_string($rawCard['vision'] ?? null) ? $rawCard['vision'] : '')) !== ''
            || $tagsInput !== []
            || ($rawCard['offered_skills'] ?? []) !== []
            || ($rawCard['wanted_skills'] ?? []) !== [];

        // Empty cards are ignored so Add Interest can start with a blank card.
        if (!$hasOtherValues) {
            continue;
        }

        $cardNumber = is_numeric($index) ? ((int) $index + 1) : count($cards) + 1;
        if ($interest === '') {
            $errors[] = "Interest card {$cardNumber} needs an interest name.";
            continue;
        }
        if (profile_text_length($interest) > PROFILE_MAX_INTEREST_LENGTH) {
            $errors[] = "Interest card {$cardNumber} must use " . PROFILE_MAX_INTEREST_LENGTH . ' characters or fewer.';
            continue;
        }

        $card = [
            'id' => null,
            'interest' => $interest,
            'mission' => null,
            'vision' => null,
            'tags' => [],
            'collaboration_type' => null,
            'time_commitment' => null,
            'availability' => null,
            'work_mode' => null,
            'working_preferences' => null,
            'offered_skills' => [],
            'wanted_skills' => [],
        ];

        foreach ([
            'collaboration_type' => PROFILE_COLLABORATION_TYPES,
            'time_commitment' => PROFILE_TIME_COMMITMENTS,
            'work_mode' => PROFILE_WORK_MODES,
        ] as $field => $options) {
            $value = $rawCard[$field] ?? '';
            if (!is_string($value)) {
                $errors[] = "Interest card {$cardNumber} has an invalid {$field}.";
                continue 2;
            }
            $value = trim($value);
            if ($value !== '' && !array_key_exists($value, $options)) {
                $errors[] = "Interest card {$cardNumber} has an invalid {$field}.";
                continue 2;
            }
            $card[$field] = $value === '' ? null : $value;
        }

        foreach ([
            'mission' => ['mission', 2000],
            'vision' => ['vision', 2000],
            'availability' => ['availability', 255],
            'working_preferences' => ['working preferences', 2000],
        ] as $field => [$label, $maxLength]) {
            $value = $rawCard[$field] ?? '';
            if (!is_string($value)) {
                $errors[] = "Interest card {$cardNumber} has an invalid {$label}.";
                continue 2;
            }
            $value = trim($value);
            if (profile_text_length($value) > $maxLength) {
                $errors[] = "Interest card {$cardNumber}'s {$label} must be {$maxLength} characters or fewer.";
                continue 2;
            }
            $card[$field] = $value === '' ? null : $value;
        }

        [$tags, $tagError] = parse_text_list($tagsInput, 'tags', PROFILE_MAX_TAGS, PROFILE_MAX_TAG_LENGTH);
        if ($tagError !== null) {
            $errors[] = "Interest card {$cardNumber}: {$tagError}";
            continue;
        }
        $card['tags'] = $tags;

        [$offered, $offeredError] = parse_option_ids(
            $rawCard['offered_skills'] ?? [],
            $skillOptions,
            'skills you offer on interest card ' . $cardNumber
        );
        [$wanted, $wantedError] = parse_option_ids(
            $rawCard['wanted_skills'] ?? [],
            $skillOptions,
            'skills you are looking for on interest card ' . $cardNumber
        );
        if ($offeredError !== null || $wantedError !== null) {
            if ($offeredError !== null) {
                $errors[] = $offeredError;
            }
            if ($wantedError !== null) {
                $errors[] = $wantedError;
            }
            continue;
        }
        $card['offered_skills'] = $offered;
        $card['wanted_skills'] = $wanted;
        $cards[] = $card;
    }

    return [$cards, $errors];
}

/** @return array{0: string[], 1: string|null} */
function parse_text_list($submitted, string $label, int $maxItems, int $maxLength): array
{
    if ($submitted === null || $submitted === '') {
        return [[], null];
    }
    if (!is_array($submitted)) {
        $submitted = [$submitted];
    }
    if (count($submitted) > $maxItems) {
        return [[], "Please add at most {$maxItems} {$label}."];
    }

    $values = [];
    foreach ($submitted as $value) {
        if (!is_string($value)) {
            return [[], "The {$label} are not valid."];
        }
        $value = preg_replace('/\s+/u', ' ', trim($value)) ?? trim($value);
        if ($value === '') {
            continue;
        }
        if (profile_text_length($value) > $maxLength) {
            return [[], "Each {$label} value must be {$maxLength} characters or fewer."];
        }
        $normalized = function_exists('mb_strtolower') ? mb_strtolower($value) : strtolower($value);
        $values[$normalized] = $value;
    }

    return [array_values($values), null];
}

/**
 * Accepts only absolute http(s) URLs, so a stored link can never run
 * script (for example a javascript: URL) when it is rendered as a link.
 */
function is_safe_web_link(string $url): bool
{
    if (strlen($url) > 255 || filter_var($url, FILTER_VALIDATE_URL) === false) {
        return false;
    }

    $scheme = strtolower((string) parse_url($url, PHP_URL_SCHEME));

    return $scheme === 'http' || $scheme === 'https';
}

/**
 * Turns a submitted list of IDs into unique integers that exist in $options.
 *
 * @return array{0: int[], 1: string|null} The IDs and an error message, if any.
 */
function parse_option_ids($submitted, array $options, string $label): array
{
    if (!is_array($submitted)) {
        return [[], "The selected {$label} are not valid."];
    }

    $ids = [];

    foreach ($submitted as $value) {
        if (!is_string($value) || !ctype_digit($value) || !isset($options[(int) $value])) {
            return [[], "The selected {$label} are not valid."];
        }

        $ids[(int) $value] = (int) $value;
    }

    if (count($ids) > PROFILE_MAX_TAGS) {
        return [[], 'Please choose at most ' . PROFILE_MAX_TAGS . " {$label}."];
    }

    return [array_values($ids), null];
}

/**
 * Decides whether $viewerId may see the contact details on $profile.
 *
 * - The owner always sees their own details.
 * - 'public': any signed-in member.
 * - 'connections': only members with an accepted connection. This relies on
 *   are_connected() from the connections module; if the module is unavailable,
 *   the details stay hidden.
 * - 'private': nobody else.
 */
function can_view_contact_info(PDO $pdo, array $profile, int $viewerId): bool
{
    $ownerId = (int) $profile['user_id'];

    if ($viewerId === $ownerId) {
        return true;
    }

    if ($profile['contact_visibility'] === 'public') {
        return true;
    }

    if ($profile['contact_visibility'] === 'connections') {
        return function_exists('are_connected') && are_connected($pdo, $viewerId, $ownerId);
    }

    return false;
}
