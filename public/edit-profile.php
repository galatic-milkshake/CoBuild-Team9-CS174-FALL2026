<?php
declare(strict_types=1);

// Displays the form for editing the current user's profile.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$userId = require_login();
$existingProfile = find_profile($pdo, $userId);

// After a failed save, show what the user submitted instead of the stored profile.
$oldInput = $_SESSION['profile_old_input'] ?? null;
unset($_SESSION['profile_old_input']);

if (is_array($oldInput) && isset($oldInput['data'])) {
    $form = $oldInput['data'];
} elseif ($existingProfile !== null) {
    $form = $existingProfile;
} else {
    $form = ['contact_visibility' => 'connections'];
}

$value = static fn (string $field): string => (string) ($form[$field] ?? '');

$pageTitle = $existingProfile === null ? 'Create your profile' : 'Edit profile';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <h1><?= e($pageTitle) ?></h1>
        <p class="muted">Tell other students what you bring and what you are looking for. Fields marked <span class="required">*</span> are required.</p>
    </div>
</div>

<form class="form" action="<?= e(app_url('actions/save-profile.php')) ?>" method="post">
    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

    <fieldset>
        <legend>About you</legend>

        <div class="field">
            <label for="display_name">Display name <span class="required">*</span></label>
            <input id="display_name" name="display_name" type="text" maxlength="100" required value="<?= e($value('display_name')) ?>">
        </div>

        <div class="field">
            <label for="headline">Headline</label>
            <input id="headline" name="headline" type="text" maxlength="160" value="<?= e($value('headline')) ?>">
            <span class="field-hint">One line, e.g. "CS junior building tools for student clubs".</span>
        </div>

        <div class="field">
            <label for="background">Background</label>
            <textarea id="background" name="background" maxlength="2000"><?= e($value('background')) ?></textarea>
            <span class="field-hint">Education, experience and past projects.</span>
        </div>

        <div class="field">
            <label for="mission">Mission</label>
            <textarea id="mission" name="mission" maxlength="2000"><?= e($value('mission')) ?></textarea>
            <span class="field-hint">What do you want to build or work on now?</span>
        </div>

        <div class="field">
            <label for="vision">Vision</label>
            <textarea id="vision" name="vision" maxlength="2000"><?= e($value('vision')) ?></textarea>
            <span class="field-hint">Where do you want this to go in the long run?</span>
        </div>
    </fieldset>

    <fieldset>
        <legend>Location</legend>

        <div class="field-row">
            <div class="field">
                <label for="campus">Campus</label>
                <input id="campus" name="campus" type="text" maxlength="100" value="<?= e($value('campus')) ?>">
            </div>

            <div class="field">
                <label for="city">City</label>
                <input id="city" name="city" type="text" maxlength="100" value="<?= e($value('city')) ?>">
            </div>
        </div>
    </fieldset>

    <fieldset>
        <legend>Contact details</legend>

        <div class="field-row">
            <div class="field">
                <label for="contact_email">Contact email</label>
                <input id="contact_email" name="contact_email" type="email" maxlength="255" value="<?= e($value('contact_email')) ?>">
                <span class="field-hint">Can be different from your login email.</span>
            </div>

            <div class="field">
                <label for="contact_link">Website or LinkedIn</label>
                <input id="contact_link" name="contact_link" type="url" maxlength="255" placeholder="https://" value="<?= e($value('contact_link')) ?>">
            </div>
        </div>

        <div class="field radio-list">
            <span class="field-label">Who can see these contact details? <span class="required">*</span></span>
            <?php foreach (PROFILE_CONTACT_VISIBILITIES as $visibility => $visibilityLabel): ?>
                <label>
                    <input
                        type="radio"
                        name="contact_visibility"
                        value="<?= e($visibility) ?>"
                        required
                        <?= $value('contact_visibility') === $visibility ? 'checked' : '' ?>
                    >
                    <?= e($visibilityLabel) ?>
                </label>
            <?php endforeach; ?>
        </div>
    </fieldset>

    <div class="form-actions">
        <button type="submit" class="button">Save profile</button>
        <?php if ($existingProfile !== null): ?>
            <a class="button button-secondary" href="<?= e(app_url('profile.php')) ?>">Cancel</a>
        <?php endif; ?>
    </div>
</form>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
