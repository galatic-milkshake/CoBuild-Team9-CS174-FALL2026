<?php
declare(strict_types=1);

// Validates profile form input and decides who may see contact details.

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
        'mission' => ['Mission', 2000],
        'vision' => ['Vision', 2000],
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

    // Skills and interests are submitted as lists of IDs.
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
        'errors' => $errors,
    ];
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
