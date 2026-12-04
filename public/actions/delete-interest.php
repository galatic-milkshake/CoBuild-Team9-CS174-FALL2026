<?php
declare(strict_types=1);

// Deletes one card from the signed-in user's Interest Map.
// The rest of the Interest Map and the profile stay unchanged.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/repositories/profile_repository.php';
require_once __DIR__ . '/../../app/services/profile_service.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

// Cards always belong to the signed-in user; no user ID is accepted from the form.
$userId = require_login();
require_valid_csrf_token();

$rawCardIndex = $_POST['card_index'] ?? '';
if (!is_string($rawCardIndex) || !ctype_digit($rawCardIndex)) {
    set_flash_message('error', 'That interest could not be found.');
    redirect_to('profile.php');
}

$cardIndex = (int) $rawCardIndex;
$interestCards = find_profile_interest_cards($pdo, $userId);

if (!array_key_exists($cardIndex, $interestCards)) {
    set_flash_message('error', 'That interest could not be found.');
    redirect_to('profile.php');
}

$deletedName = (string) $interestCards[$cardIndex]['interest'];
array_splice($interestCards, $cardIndex, 1);

try {
    save_interest_cards($pdo, $userId, array_values($interestCards));
} catch (PDOException $exception) {
    error_log('Deleting an interest failed: ' . $exception->getMessage());
    set_flash_message('error', 'The interest could not be deleted. Please try again.');
    redirect_to('profile.php');
}

set_flash_message('success', 'Deleted "' . $deletedName . '" from your Interest Map.');
redirect_to('profile.php');
