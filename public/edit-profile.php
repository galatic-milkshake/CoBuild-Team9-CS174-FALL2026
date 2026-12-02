<?php
declare(strict_types=1);

// Displays the form for editing the current user's profile.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$userId = require_login();
$skillOptions = list_skills($pdo);
$interestOptions = list_interests($pdo);
$existingProfile = find_profile($pdo, $userId);

// After a failed save, show what the user submitted instead of the stored profile.
$oldInput = $_SESSION['profile_old_input'] ?? null;
unset($_SESSION['profile_old_input']);

if (is_array($oldInput) && isset($oldInput['data'])) {
    $form = $oldInput['data'];
    $selectedOffered = $oldInput['offered_skill_ids'];
    $selectedWanted = $oldInput['wanted_skill_ids'];
    $selectedInterests = $oldInput['interest_ids'];
} elseif ($existingProfile !== null) {
    $form = $existingProfile;
    $storedSkills = find_profile_skills($pdo, $userId);
    $selectedOffered = array_keys($storedSkills['offered']);
    $selectedWanted = array_keys($storedSkills['wanted']);
    $selectedInterests = array_keys(find_profile_interests($pdo, $userId));
} else {
    $form = ['contact_visibility' => 'connections'];
    $selectedOffered = [];
    $selectedWanted = [];
    $selectedInterests = [];
}

$value = static fn (string $field): string => (string) ($form[$field] ?? '');

$renderOptions = static function (array $options, string $selected): void {
    echo '<option value="">Not specified</option>';

    foreach ($options as $optionValue => $optionLabel) {
        printf(
            '<option value="%s"%s>%s</option>',
            e($optionValue),
            (string) $optionValue === $selected ? ' selected' : '',
            e($optionLabel)
        );
    }
};

$renderChoices = static function (string $name, array $options, array $selectedIds): void {
    foreach ($options as $optionId => $optionLabel) {
        $inputId = $name . '-' . $optionId;
        printf(
            '<label class="choice" for="%s"><input type="checkbox" id="%s" name="%s[]" value="%d"%s> %s</label>',
            e($inputId),
            e($inputId),
            e($name),
            (int) $optionId,
            in_array((int) $optionId, $selectedIds, true) ? ' checked' : '',
            e($optionLabel)
        );
    }
};

$pageTitle = $existingProfile === null ? 'Create your profile' : 'Edit profile';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <h1><?= e($pageTitle) ?></h1>
        <p class="muted">Tell other students what you bring and what you are looking for. Fields marked <span class="required">*</span> are required.</p>
    </div>
</div>

<form class="form" action="<?= e(app_url('actions/save-profile.php')) ?>" method="post" enctype="multipart/form-data">
    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

    <fieldset>
        <legend>Profile photo</legend>

        <?php $currentPhoto = $existingProfile['photo_filename'] ?? null; ?>
        <div class="photo-field">
            <?= profile_avatar($currentPhoto, (string) ($existingProfile['display_name'] ?? $value('display_name')), 'lg') ?>
            <div class="field">
                <label for="photo"><?= $currentPhoto === null ? 'Add a photo' : 'Change photo' ?></label>
                <input id="photo" name="photo" type="file" accept="image/jpeg,image/png,image/webp">
                <span class="field-hint">JPG, PNG or WebP, up to 2 MB. It is cropped to a square and shown next to your name.</span>
                <?php if ($currentPhoto !== null): ?>
                    <label class="choice-inline" for="remove_photo">
                        <input type="checkbox" id="remove_photo" name="remove_photo" value="1"> Remove my photo
                    </label>
                <?php endif; ?>
            </div>
        </div>
    </fieldset>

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
        <legend>How you want to collaborate</legend>

        <div class="field-row">
            <div class="field">
                <label for="collaboration_type">Looking for</label>
                <select id="collaboration_type" name="collaboration_type">
                    <?php $renderOptions(PROFILE_COLLABORATION_TYPES, $value('collaboration_type')); ?>
                </select>
            </div>

            <div class="field">
                <label for="time_commitment">Time commitment</label>
                <select id="time_commitment" name="time_commitment">
                    <?php $renderOptions(PROFILE_TIME_COMMITMENTS, $value('time_commitment')); ?>
                </select>
            </div>
        </div>

        <div class="field-row">
            <div class="field">
                <label for="work_mode">Work mode</label>
                <select id="work_mode" name="work_mode">
                    <?php $renderOptions(PROFILE_WORK_MODES, $value('work_mode')); ?>
                </select>
            </div>

            <div class="field">
                <label for="availability">Availability</label>
                <input id="availability" name="availability" type="text" maxlength="255" value="<?= e($value('availability')) ?>">
                <span class="field-hint">e.g. "Weekday evenings and Saturday mornings".</span>
            </div>
        </div>

        <div class="field">
            <label for="working_preferences">Working preferences</label>
            <textarea id="working_preferences" name="working_preferences" maxlength="2000"><?= e($value('working_preferences')) ?></textarea>
            <span class="field-hint">Communication style, tools you like, how you handle deadlines.</span>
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
        <legend>Skills</legend>

        <p class="field-label">Skills I offer <span class="muted">(up to <?= PROFILE_MAX_TAGS ?>)</span></p>
        <div class="choice-grid">
            <?php $renderChoices('offered_skills', $skillOptions, $selectedOffered); ?>
        </div>

        <p class="field-label">Skills I'm looking for <span class="muted">(up to <?= PROFILE_MAX_TAGS ?>)</span></p>
        <div class="choice-grid">
            <?php $renderChoices('wanted_skills', $skillOptions, $selectedWanted); ?>
        </div>
    </fieldset>

    <fieldset>
        <legend>Interests</legend>
        <p class="muted">Up to <?= PROFILE_MAX_TAGS ?>.</p>
        <div class="choice-grid">
            <?php $renderChoices('interests', $interestOptions, $selectedInterests); ?>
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
                        <?= $value('contact_visibility') === $visibility ? 'checked' : '' ?>
                    >
                    <?= e($visibilityLabel) ?>
                </label>
            <?php endforeach; ?>
        </div>
    </fieldset>

    <div class="form-actions">
        <button type="submit" class="button">Save profile</button>
        <a class="button button-secondary" href="<?= e(app_url($existingProfile === null ? 'dashboard.php' : 'profile.php')) ?>">Cancel</a>
    </div>
</form>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
