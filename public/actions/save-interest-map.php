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

$rawCardIndex = $_POST['card_index'] ?? '';
$targetCardIndex = null;
if ($rawCardIndex !== '') {
    if (!is_string($rawCardIndex) || !ctype_digit($rawCardIndex)) {
        abort_request(422, 'That Interest Map card is not valid.');
    }
    $targetCardIndex = (int) $rawCardIndex;
}

// "Add Interest" sends one new card to add next to the existing ones.
$addingNew = $targetCardIndex === null && ($_POST['mode'] ?? '') === 'new';

if ($addingNew) {
    $interestMapReturnPath = 'interest-map.php?new=1';
} else {
    $interestMapReturnPath = $targetCardIndex === null
        ? 'interest-map.php'
        : 'interest-map.php?card=' . $targetCardIndex;
}

$rawInterestCards = $_POST['interest_cards'] ?? [];
[$normalizedInput, $customSkillNames, $customSkillErrors] = normalize_custom_interest_skills($rawInterestCards);

if ($customSkillErrors !== []) {
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    foreach ($customSkillErrors as $error) {
        set_flash_message('error', $error);
    }
    redirect_to($interestMapReturnPath);
}

$existingCards = null;
if ($targetCardIndex !== null) {
    $existingCards = find_profile_interest_cards($pdo, $userId);
    if (!array_key_exists($targetCardIndex, $existingCards)) {
        set_flash_message('error', 'That Interest Map card could not be found.');
        redirect_to('interest-map.php');
    }
}

try {
    $customSkillIds = ensure_profile_skill_names($pdo, $customSkillNames);
    $normalizedInput = merge_custom_interest_skill_ids($normalizedInput, $customSkillIds);
} catch (PDOException $exception) {
    error_log('Preparing custom Interest Map skills failed: ' . $exception->getMessage());
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    set_flash_message('error', 'Your custom skills could not be added. Please try again.');
    redirect_to($interestMapReturnPath);
}

[$interestCards, $errors] = parse_interest_cards($normalizedInput, list_skills($pdo));

if ($errors !== []) {
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    foreach ($errors as $error) {
        set_flash_message('error', $error);
    }
    redirect_to($interestMapReturnPath);
}

if ($targetCardIndex !== null) {
    if (count($interestCards) > 1) {
        $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
        set_flash_message('error', 'Only the selected Interest Map card may be edited here.');
        redirect_to($interestMapReturnPath);
    }

    if ($interestCards === []) {
        array_splice($existingCards, $targetCardIndex, 1);
    } else {
        $existingCards[$targetCardIndex] = $interestCards[0];
    }
    ksort($existingCards);
    $interestCards = array_values($existingCards);
}

if ($addingNew) {
    if (count($interestCards) !== 1) {
        $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
        set_flash_message('error', $interestCards === []
            ? 'Give your new interest a name before saving.'
            : 'Add one interest at a time.');
        redirect_to($interestMapReturnPath);
    }

    $existingCards = find_profile_interest_cards($pdo, $userId);
    if (count($existingCards) >= PROFILE_MAX_INTEREST_CARDS) {
        set_flash_message('error', 'You can have at most ' . PROFILE_MAX_INTEREST_CARDS . ' interests. Delete one to add another.');
        redirect_to('profile.php');
    }
    $newInterestName = $interestCards[0]['interest'];
    $interestCards = array_merge($existingCards, $interestCards);
}

try {
    save_interest_cards($pdo, $userId, $interestCards);
} catch (PDOException $exception) {
    error_log('Saving Interest Map failed: ' . $exception->getMessage());
    $_SESSION['interest_map_old_input'] = ['interest_cards' => $rawInterestCards];
    set_flash_message('error', 'Your Interest Map could not be saved. Please try again.');
    redirect_to($interestMapReturnPath);
}

if ($addingNew) {
    set_flash_message('success', 'Added “' . $newInterestName . '” to your Interest Map.');
    redirect_to('profile.php#interest-map-heading');
}

set_flash_message('success', 'Your Interest Map has been saved.');
redirect_to($targetCardIndex === null ? 'profile.php' : 'discover.php');
