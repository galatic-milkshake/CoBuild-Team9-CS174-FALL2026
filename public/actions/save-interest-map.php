<?php
declare(strict_types=1);

// Saves Interest Map cards without changing the rest of the profile.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

$userId = require_login();
require_valid_csrf_token();

$rawInterestCards = $_POST['interest_cards'] ?? [];
[$normalizedInput, $customSkillNames, $customSkillErrors] = normalize_custom_interest_skills($rawInterestCards);

if ($customSkillErrors !== []) {
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    foreach ($customSkillErrors as $error) {
        set_flash_message('error', $error);
    }
    redirect_to('interest-map.php');
}

try {
    $customSkillIds = ensure_profile_skill_names($pdo, $customSkillNames);
    $normalizedInput = merge_custom_interest_skill_ids($normalizedInput, $customSkillIds);
} catch (PDOException $exception) {
    error_log('Preparing custom Interest Map skills failed: ' . $exception->getMessage());
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    set_flash_message('error', 'Your custom skills could not be added. Please try again.');
    redirect_to('interest-map.php');
}

[$interestCards, $errors] = parse_interest_cards($normalizedInput, list_skills($pdo));

if ($errors !== []) {
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    foreach ($errors as $error) {
        set_flash_message('error', $error);
    }
    redirect_to('interest-map.php');
}

try {
    save_interest_cards($pdo, $userId, $interestCards);
} catch (PDOException $exception) {
    error_log('Saving Interest Map failed: ' . $exception->getMessage());
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    set_flash_message('error', 'Your Interest Map could not be saved. Please try again.');
    redirect_to('interest-map.php');
}

set_flash_message('success', 'Your Interest Map has been saved.');
redirect_to('profile.php');
