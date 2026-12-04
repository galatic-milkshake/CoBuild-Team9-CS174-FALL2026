<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

require_once __DIR__ . '/profile_service.php';

/** Compare normalized profile options and skill/interest IDs from the shared repository. */
function compatibility_reasons(
    ?array $viewer,
    array $candidate,
    array $viewerSkills,
    array $candidateSkills,
    array $viewerInterests,
    array $candidateInterests
): array {
    if ($viewer === null) {
        return [];
    }

    $reasons = [];
    foreach ([
        ['They offer skills you want', $candidateSkills['offered'], $viewerSkills['wanted']],
        ['You offer skills they want', $viewerSkills['offered'], $candidateSkills['wanted']],
        ['Shared interests', $viewerInterests, $candidateInterests],
    ] as [$label, $offered, $wanted]) {
        $matches = array_intersect_key($offered, $wanted);
        if ($matches !== []) {
            $reasons[] = $label . ': ' . implode(', ', $matches);
        }
    }

    $viewerType = $viewer['collaboration_type'];
    $candidateType = $candidate['collaboration_type'];
    if ($viewerType !== null && $viewerType === $candidateType && !in_array($viewerType, ['mentor', 'mentee'], true)) {
        $reasons[] = 'You both want a ' . PROFILE_COLLABORATION_TYPES[$viewerType] . ' collaboration.';
    }
    if (in_array([$viewerType, $candidateType], [['mentor', 'mentee'], ['mentee', 'mentor']], true)) {
        $reasons[] = 'Your mentor and mentee roles complement each other.';
    }

    foreach ([
        'campus' => 'Same campus',
        'city' => 'Same city',
        'availability' => 'Shared availability',
        'working_preferences' => 'Shared working preferences',
    ] as $field => $label) {
        $value = trim((string) $viewer[$field]);
        if ($value !== '' && strcasecmp($value, trim((string) $candidate[$field])) === 0) {
            $reasons[] = $label . ': ' . $value;
        }
    }

    $viewerTime = $viewer['time_commitment'];
    if ($viewerTime !== null && $viewerTime === $candidate['time_commitment']) {
        $reasons[] = 'Same weekly commitment: ' . PROFILE_TIME_COMMITMENTS[$viewerTime];
    }

    $viewerMode = $viewer['work_mode'];
    $candidateMode = $candidate['work_mode'];
    if ($viewerMode !== null && $candidateMode !== null) {
        $sharedMode = $viewerMode === 'hybrid' ? $candidateMode : $viewerMode;
        if ($viewerMode === $candidateMode || in_array('hybrid', [$viewerMode, $candidateMode], true)) {
            $reasons[] = 'Compatible work mode: ' . PROFILE_WORK_MODES[$sharedMode];
        }
    }

    return $reasons;
}
