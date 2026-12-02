<?php
declare(strict_types=1);

// Displays a user's profile.
//   profile.php         -> the signed-in user's own profile
//   profile.php?id=42   -> the profile of user 42
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/repositories/connection_repository.php';
require_once __DIR__ . '/../app/repositories/message_repository.php';
require_once __DIR__ . '/../app/services/connection_service.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$viewerId = require_login();

$requestedId = $_GET['id'] ?? '';

if ($requestedId === '') {
    $profileUserId = $viewerId;
} elseif (is_string($requestedId) && ctype_digit($requestedId) && (int) $requestedId > 0) {
    $profileUserId = (int) $requestedId;
} else {
    $profileUserId = 0;
}

$profile = $profileUserId > 0 ? find_profile($pdo, $profileUserId) : null;
$isOwner = $profileUserId === $viewerId;

if ($profile === null && $isOwner) {
    set_flash_message('info', 'Create your profile so other students can find you.');
    redirect_to('edit-profile.php');
}

if ($profile === null) {
    http_response_code(404);
    $pageTitle = 'Profile not found';
    require __DIR__ . '/../app/views/partials/header.php';
    ?>
    <div class="card">
        <h1>Profile not found</h1>
        <p>This profile does not exist or is no longer available.</p>
        <a class="button button-secondary" href="<?= e(app_url('discover.php')) ?>">Back to Discover</a>
    </div>
    <?php
    require __DIR__ . '/../app/views/partials/footer.php';
    exit;
}

$skills = find_profile_skills($pdo, $profileUserId);
$interests = find_profile_interests($pdo, $profileUserId);
$showContact = can_view_contact_info($pdo, $profile, $viewerId);
$connectionState = $isOwner ? 'self' : connection_state($pdo, $viewerId, $profileUserId);

$summaryTags = array_filter([
    profile_option_label(PROFILE_COLLABORATION_TYPES, $profile['collaboration_type']),
    profile_option_label(PROFILE_TIME_COMMITMENTS, $profile['time_commitment']),
    profile_option_label(PROFILE_WORK_MODES, $profile['work_mode']),
]);
$location = implode(' · ', array_filter([$profile['campus'], $profile['city']]));

$pageTitle = $profile['display_name'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<section class="card">
    <div class="page-header">
        <div class="identity">
            <?= profile_avatar($profile['photo_filename'], $profile['display_name'], 'lg') ?>
            <div>
                <h1 class="profile-name"><?= e($profile['display_name']) ?></h1>
                <?php if ($profile['headline'] !== null): ?>
                    <p class="profile-headline"><?= e($profile['headline']) ?></p>
                <?php endif; ?>
                <?php if ($location !== ''): ?>
                    <p class="muted"><?= e($location) ?></p>
                <?php endif; ?>
            </div>
        </div>
        <?php if ($isOwner): ?>
            <a class="button" href="<?= e(app_url('edit-profile.php')) ?>">Edit profile</a>
        <?php endif; ?>
    </div>

    <?php if ($summaryTags !== []): ?>
        <ul class="tag-list" aria-label="Collaboration summary">
            <?php foreach ($summaryTags as $tag): ?>
                <li class="tag tag-primary"><?= e($tag) ?></li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<?php if (!$isOwner): ?>
    <section class="card" aria-labelledby="connection-heading">
        <h2 id="connection-heading">Connect with <?= e($profile['display_name']) ?></h2>

        <?php if ($connectionState === 'accepted'): ?>
            <p>You are connected. You can now message each other.</p>
            <a class="button" href="<?= e(app_url('conversation.php?user_id=' . $profileUserId)) ?>">Start a conversation</a>
        <?php elseif ($connectionState === 'outgoing_pending'): ?>
            <p class="muted">Your connection request is waiting for a response.</p>
            <a class="button button-secondary" href="<?= e(app_url('connections.php')) ?>">View connections</a>
        <?php elseif ($connectionState === 'declined_by_them'): ?>
            <p class="muted">Your earlier connection request was declined, so you can't send another one.</p>
        <?php elseif ($connectionState === 'incoming_pending'): ?>
            <p class="muted">This person has already sent you a request.</p>
            <a class="button" href="<?= e(app_url('connections.php')) ?>">Review request</a>
        <?php else: ?>
            <form class="form" action="<?= e(app_url('actions/send-request.php')) ?>" method="post">
                <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                <input type="hidden" name="recipient_id" value="<?= $profileUserId ?>">
                <div class="field">
                    <label for="connection-message">Message</label>
                    <textarea id="connection-message" name="message" maxlength="1000" required></textarea>
                    <span class="field-hint">Explain what you would like to collaborate on.</span>
                </div>
                <div class="form-actions">
                    <button class="button" type="submit">Send connection request</button>
                </div>
            </form>
        <?php endif; ?>
    </section>
<?php endif; ?>

<?php
$textSections = [
    'background' => 'Background',
    'mission' => 'Mission',
    'vision' => 'Vision',
];
$hasText = array_filter(array_map(static fn (string $field) => $profile[$field], array_keys($textSections)));
?>
<?php if ($hasText !== []): ?>
    <section class="card">
        <?php foreach ($textSections as $field => $heading): ?>
            <?php if ($profile[$field] !== null): ?>
                <h2><?= e($heading) ?></h2>
                <p class="profile-text"><?= e($profile[$field]) ?></p>
            <?php endif; ?>
        <?php endforeach; ?>
    </section>
<?php endif; ?>

<section class="card">
    <div class="profile-grid">
        <div>
            <h2>Skills offered</h2>
            <?php if ($skills['offered'] === []): ?>
                <p class="muted">None listed.</p>
            <?php else: ?>
                <ul class="tag-list">
                    <?php foreach ($skills['offered'] as $skillName): ?>
                        <li class="tag"><?= e($skillName) ?></li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </div>
        <div>
            <h2>Looking for</h2>
            <?php if ($skills['wanted'] === []): ?>
                <p class="muted">None listed.</p>
            <?php else: ?>
                <ul class="tag-list">
                    <?php foreach ($skills['wanted'] as $skillName): ?>
                        <li class="tag"><?= e($skillName) ?></li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </div>
    </div>

    <h2>Interests</h2>
    <?php if ($interests === []): ?>
        <p class="muted">None listed.</p>
    <?php else: ?>
        <ul class="tag-list">
            <?php foreach ($interests as $interestName): ?>
                <li class="tag"><?= e($interestName) ?></li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<?php if ($profile['availability'] !== null || $profile['working_preferences'] !== null): ?>
    <section class="card">
        <h2>Working style</h2>
        <dl class="detail-list">
            <?php if ($profile['availability'] !== null): ?>
                <dt>Availability</dt>
                <dd><?= e($profile['availability']) ?></dd>
            <?php endif; ?>
            <?php if ($profile['working_preferences'] !== null): ?>
                <dt>Preferences</dt>
                <dd class="profile-text"><?= e($profile['working_preferences']) ?></dd>
            <?php endif; ?>
        </dl>
    </section>
<?php endif; ?>

<section class="card">
    <h2>Contact</h2>
    <?php if (!$showContact): ?>
        <p class="muted">
            <?= $profile['contact_visibility'] === 'connections'
                ? 'Contact details are shared with accepted connections only.'
                : 'This member keeps their contact details private.' ?>
        </p>
    <?php elseif ($profile['contact_email'] === null && $profile['contact_link'] === null): ?>
        <p class="muted">No contact details added.</p>
    <?php else: ?>
        <dl class="detail-list">
            <?php if ($profile['contact_email'] !== null): ?>
                <dt>Email</dt>
                <dd><a href="mailto:<?= e($profile['contact_email']) ?>"><?= e($profile['contact_email']) ?></a></dd>
            <?php endif; ?>
            <?php if ($profile['contact_link'] !== null): ?>
                <dt>Link</dt>
                <dd><a href="<?= e($profile['contact_link']) ?>" rel="noopener noreferrer nofollow" target="_blank"><?= e($profile['contact_link']) ?></a></dd>
            <?php endif; ?>
        </dl>
    <?php endif; ?>

    <?php if ($isOwner): ?>
        <p class="field-hint">
            Visible to: <?= e(profile_option_label(PROFILE_CONTACT_VISIBILITIES, $profile['contact_visibility'])) ?>
        </p>
    <?php endif; ?>
</section>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
