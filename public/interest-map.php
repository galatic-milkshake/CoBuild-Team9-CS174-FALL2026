<?php
declare(strict_types=1);

// Edits the signed-in user's Interest Map independently from their profile.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';
require_once __DIR__ . '/../app/services/discovery_service.php';

$userId = require_login();
$profile = find_profile($pdo, $userId);

if ($profile === null) {
    set_flash_message('info', 'Create your profile before adding an Interest Map.');
    redirect_to('edit-profile.php');
}

$requestedCard = $_GET['card'] ?? '';
$selectedCardIndex = null;
if ($requestedCard !== '') {
    if (!is_string($requestedCard) || !ctype_digit($requestedCard)) {
        set_flash_message('error', 'That Interest Map card is not valid.');
        redirect_to('interest-map.php');
    }
    $selectedCardIndex = (int) $requestedCard;
}

$oldInput = $_SESSION['interest_map_old_input'] ?? null;
unset($_SESSION['interest_map_old_input']);

if (is_array($oldInput) && isset($oldInput['interest_cards']) && is_array($oldInput['interest_cards'])) {
    $interestCards = $oldInput['interest_cards'];
} else {
    $interestCards = find_profile_interest_cards($pdo, $userId);
}

if ($interestCards === []) {
    $interestCards = [[
        'id' => null,
        'interest' => '',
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
    ]];
}

if ($selectedCardIndex !== null) {
    if (!array_key_exists($selectedCardIndex, $interestCards)) {
        set_flash_message('error', 'That Interest Map card could not be found.');
        redirect_to('interest-map.php');
    }

    $interestCards = [$selectedCardIndex => $interestCards[$selectedCardIndex]];
}

$editingSingleCard = $selectedCardIndex !== null;

$skillOptions = list_skills($pdo);
$interestSuggestions = discovery_popular_suggestions($pdo, $userId);
$pageTitle = $editingSingleCard ? 'Edit Interest' : 'Interest Map';
$backPath = $editingSingleCard ? 'discover.php' : 'profile.php';
$backLabel = $editingSingleCard ? 'Back to Discover' : 'Back to profile';
$pageScripts = ['assets/js/profile-editor.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <p class="profile-intro-kicker">Your collaboration map</p>
        <h1><?= $editingSingleCard ? 'Edit Interest' : 'Interest Map' ?></h1>
        <p class="muted">
            <?= $editingSingleCard
                ? 'Update only this interest. Your other Interest Map cards will stay unchanged.'
                : 'Keep each interest focused. Add tags, skills and the kind of collaboration you want for that area.' ?>
        </p>
    </div>
    <a class="button button-secondary" href="<?= e(app_url($backPath)) ?>"><?= e($backLabel) ?></a>
</div>

<form class="form" action="<?= e(app_url('actions/save-interest-map.php')) ?>" method="post">
    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
    <?php if ($editingSingleCard): ?>
        <input type="hidden" name="card_index" value="<?= $selectedCardIndex ?>">
    <?php endif; ?>
    <?php require __DIR__ . '/../app/views/partials/interest_map_editor.php'; ?>
    <div class="form-actions">
        <button type="submit" class="button">Save Interest Map</button>
        <a class="button button-secondary" href="<?= e(app_url($backPath)) ?>">Cancel</a>
    </div>
</form>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
