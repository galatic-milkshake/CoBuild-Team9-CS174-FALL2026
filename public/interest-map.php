<?php
declare(strict_types=1);

// Edits the signed-in user's Interest Map independently from their profile.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$userId = require_login();
$profile = find_profile($pdo, $userId);

if ($profile === null) {
    set_flash_message('info', 'Create your profile before adding an Interest Map.');
    redirect_to('edit-profile.php');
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

$skillOptions = list_skills($pdo);
$pageTitle = 'Interest Map';
$pageScripts = ['assets/js/profile-editor.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <p class="profile-intro-kicker">Your collaboration map</p>
        <h1>Interest Map</h1>
        <p class="muted">Keep each interest focused. Add tags, skills and the kind of collaboration you want for that area.</p>
    </div>
    <a class="button button-secondary" href="<?= e(app_url('profile.php')) ?>">Back to profile</a>
</div>

<form class="form" action="<?= e(app_url('actions/save-interest-map.php')) ?>" method="post">
    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
    <?php require __DIR__ . '/../app/views/partials/interest_map_editor.php'; ?>
    <div class="form-actions">
        <button type="submit" class="button">Save Interest Map</button>
        <a class="button button-secondary" href="<?= e(app_url('profile.php')) ?>">Cancel</a>
    </div>
</form>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
