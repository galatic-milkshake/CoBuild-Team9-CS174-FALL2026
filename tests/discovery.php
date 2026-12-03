<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/services/discovery_service.php';

function check_discovery(bool $condition, string $description): void
{
    if (!$condition) {
        throw new RuntimeException($description);
    }
}

$options = [
    'skill' => ['Offered skill', [1 => 'PHP']],
    'interest' => ['Interest', [2 => 'Education']],
    'collaboration_type' => ['Collaboration type', PROFILE_COLLABORATION_TYPES],
    'time_commitment' => ['Time commitment', PROFILE_TIME_COMMITMENTS],
];
[$filters, $page, $errors] = validate_discovery_filters([
    'skill' => '1',
    'interest' => '2',
    'collaboration_type' => 'project_partner',
    'time_commitment' => '5_to_10',
    'location' => '  San Jose  ',
    'page' => '2',
], $options);
check_discovery($errors === [] && $page === 2 && $filters === [
    'skill' => 1,
    'interest' => 2,
    'collaboration_type' => 'project_partner',
    'time_commitment' => '5_to_10',
    'location' => 'San Jose',
], 'Valid filters should be normalized.');

[$filters, $page, $errors] = validate_discovery_filters([
    'skill' => ['1'], 'interest' => '99', 'collaboration_type' => 'other',
    'time_commitment' => '5', 'location' => str_repeat('a', 101), 'page' => '-1',
], $options);
check_discovery($filters === [] && $page === 1 && count($errors) === 6,
    'Malformed, unknown, and out-of-range filters should be rejected.');

[$filters, , $errors] = validate_discovery_filters(['location' => "St. John's"], $options);
check_discovery($errors === [] && $filters['location'] === "St. John's",
    'A location containing an apostrophe should remain literal.');

$viewer = [
    'collaboration_type' => 'mentor', 'time_commitment' => '5_to_10', 'availability' => 'Friday',
    'work_mode' => 'hybrid', 'working_preferences' => 'Weekly call', 'campus' => 'SJSU', 'city' => null,
];
$candidate = array_replace($viewer, ['collaboration_type' => 'mentee', 'work_mode' => 'remote', 'campus' => 'sjsu']);
$viewerSkills = ['offered' => [1 => 'PHP'], 'wanted' => [2 => 'Design']];
$candidateSkills = ['offered' => [2 => 'Design'], 'wanted' => [1 => 'PHP']];
$interests = [3 => 'Education'];
$reasons = compatibility_reasons($viewer, $candidate, $viewerSkills, $candidateSkills, $interests, $interests);
check_discovery($reasons === [
    'They offer skills you want: Design',
    'You offer skills they want: PHP',
    'Shared interests: Education',
    'Your mentor and mentee roles complement each other.',
    'Same campus: SJSU',
    'Shared availability: Friday',
    'Shared working preferences: Weekly call',
    'Same weekly commitment: 5–10 hours a week',
    'Compatible work mode: Remote',
], 'Both skill directions and compatible working conditions should produce specific reasons.');
check_discovery(compatibility_reasons(null, $candidate, $viewerSkills, $candidateSkills, [], []) === [],
    'A viewer without a profile should get no personalized reasons.');

$other = array_replace($candidate, [
    'collaboration_type' => 'mentor', 'time_commitment' => 'over_20', 'availability' => null,
    'work_mode' => 'in_person', 'working_preferences' => null, 'campus' => null,
]);
check_discovery(compatibility_reasons(
    array_replace($viewer, ['work_mode' => 'remote']),
    $other,
    $viewerSkills,
    $viewerSkills,
    [],
    []
) === [], 'Different preferences and two mentor roles should produce no reasons.');

check_discovery(
    discovery_normalize_text('  Machine-Learning  ') === 'machine learning',
    'Interest and tag text should be normalized before matching.'
);
check_discovery(
    discovery_interest_match_score('Machine Learning', 'machine-learning projects') === 2,
    'Related interest names should match through normalized terms.'
);
check_discovery(
    discovery_interest_match_score('Photography', 'Accounting') === 0,
    'Unrelated interest names should not match.'
);
check_discovery(
    discovery_shared_tags(['Web Design', 'Music'], ['web-design', 'Cooking']) === ['Web Design'],
    'Tags should match case-insensitively after punctuation normalization.'
);
check_discovery(
    discovery_work_mode_match_score('remote', 'remote') === 2
        && discovery_work_mode_match_score('remote', 'hybrid') === 1,
    'Exact work mode matches should rank ahead of hybrid compatibility.'
);
$priorityMatch = discovery_interest_match(
    ['interest' => 'Machine Learning', 'tags' => ['AI'], 'work_mode' => 'remote'],
    [
        ['interest' => 'Machine Learning', 'tags' => [], 'work_mode' => 'remote'],
        ['interest' => 'Cooking', 'tags' => ['AI'], 'work_mode' => 'in_person'],
    ],
    ['work_mode' => 'remote', 'campus' => 'SJSU', 'city' => 'San Jose'],
    ['work_mode' => 'in_person', 'campus' => 'Other', 'city' => 'Other']
);
check_discovery(
    $priorityMatch !== null && $priorityMatch['shared_tags'] === ['AI'],
    'A shared tag should outrank an exact interest-name match.'
);
$fallbackMatch = discovery_interest_match(
    ['interest' => 'Machine Learning', 'tags' => [], 'work_mode' => 'remote'],
    [['interest' => '', 'tags' => [], 'work_mode' => 'remote']],
    ['work_mode' => 'remote', 'campus' => 'SJSU', 'city' => 'San Jose'],
    ['work_mode' => 'in_person', 'campus' => 'Other', 'city' => 'Other']
);
check_discovery(
    $fallbackMatch === null,
    'Work mode alone should not make an unrelated person an Interest Map match.'
);
check_discovery(
    discovery_skill_fit_score(
        ['offered_skills' => [1], 'wanted_skills' => [2]],
        ['offered_skills' => [2], 'wanted_skills' => [1]]
    ) === 2,
    'Complementary offered and wanted skills should strengthen a relevant match.'
);

echo "Discovery tests passed.\n";
