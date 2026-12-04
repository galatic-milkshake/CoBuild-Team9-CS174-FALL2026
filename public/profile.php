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

$skillOptions = list_skills($pdo);
$interestCards = find_profile_interest_cards($pdo, $profileUserId);
$showContact = can_view_contact_info($pdo, $profile, $viewerId);
$connectionState = $isOwner ? 'self' : connection_state($pdo, $viewerId, $profileUserId);

$location = implode(' · ', array_filter([$profile['campus'], $profile['city']]));

$pageTitle = $profile['display_name'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<section class="card profile-intro-card">
    <div class="page-header">
        <div class="profile-intro-identity">
            <?= profile_avatar_html($profile, 'xl') ?>
            <div>
            <p class="profile-intro-kicker">Nice to meet you</p>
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
            <div class="form-actions">
                <a class="button" href="<?= e(app_url('edit-profile.php')) ?>">Edit profile</a>
            </div>
        <?php endif; ?>
    </div>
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
// Mission and vision are shown on each interest card below.
$textSections = [
    'background' => 'Background',
];
$hasText = array_filter(array_map(static fn (string $field) => $profile[$field], array_keys($textSections)));
?>
<?php if ($hasText !== []): ?>
    <details class="card profile-more">
        <summary>More about <?= e($profile['display_name']) ?></summary>
        <div class="profile-more-content">
        <?php foreach ($textSections as $field => $heading): ?>
            <?php if ($profile[$field] !== null): ?>
                <h2><?= e($heading) ?></h2>
                <p class="profile-text"><?= e($profile[$field]) ?></p>
            <?php endif; ?>
        <?php endforeach; ?>
        </div>
    </details>
<?php endif; ?>

<section class="card profile-interest-map" aria-labelledby="interest-map-heading">
    <div class="section-heading">
        <div>
            <h2 id="interest-map-heading">Interest map</h2>
            <p class="muted">Explore the focus areas behind <?= e($profile['display_name']) ?>’s profile.</p>
        </div>
        <?php if ($isOwner): ?>
            <a class="button button-secondary interest-count-action" href="<?= e(app_url('interest-map.php?new=1')) ?>">
                <span aria-hidden="true">+</span> Add Interest
            </a>
        <?php elseif ($interestCards !== []): ?>
            <span class="interest-count"><?= count($interestCards) ?> <?= count($interestCards) === 1 ? 'interest' : 'interests' ?></span>
        <?php endif; ?>
    </div>

    <?php if ($interestCards === []): ?>
        <p class="muted">No interests listed yet.</p>
    <?php else: ?>
        <div class="interest-card-grid">
            <?php $interestNumber = 0; ?>
            <?php foreach ($interestCards as $cardIndex => $interestCard): ?>
                <?php $interestNumber++; ?>
                <?php $interestHeadingId = 'interest-card-heading-' . $cardIndex; ?>
                <article class="interest-card" aria-labelledby="<?= e($interestHeadingId) ?>">
                    <div class="interest-card-header">
                        <div>
                            <p class="interest-card-kicker">Interest <?= e(str_pad((string) $interestNumber, 2, '0', STR_PAD_LEFT)) ?></p>
                            <h3 id="<?= e($interestHeadingId) ?>"><?= e($interestCard['interest']) ?></h3>
                        </div>
                        <?php if ($isOwner): ?>
                            <div class="interest-card-actions">
                                <a class="button button-secondary interest-card-edit"
                                    href="<?= e(app_url('interest-map.php?card=' . $cardIndex)) ?>"
                                    aria-label="<?= e('Edit interest ' . $interestCard['interest']) ?>">Edit</a>
                                <form class="inline-form" method="post" action="<?= e(app_url('actions/delete-interest.php')) ?>"
                                    data-confirm="<?= e('Delete "' . $interestCard['interest'] . '" from your Interest Map? This cannot be undone.') ?>">
                                    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                                    <input type="hidden" name="card_index" value="<?= (int) $cardIndex ?>">
                                    <button class="button interest-card-delete" type="submit"
                                        aria-label="<?= e('Delete interest ' . $interestCard['interest']) ?>">Delete</button>
                                </form>
                            </div>
                        <?php endif; ?>
                    </div>
                    <?php if ($interestCard['tags'] !== []): ?>
                        <ul class="tag-list" aria-label="Tags for this interest">
                            <?php foreach ($interestCard['tags'] as $tag): ?>
                                <li class="tag"><?= e($tag) ?></li>
                            <?php endforeach; ?>
                        </ul>
                    <?php endif; ?>
                    <?php require __DIR__ . '/../app/views/partials/interest_card_purpose.php'; ?>
                    <div class="interest-card-skills">
                        <div>
                            <h4>Skills offered</h4>
                            <?php if ($interestCard['offered_skills'] === []): ?>
                                <p class="muted">None listed.</p>
                            <?php else: ?>
                                <ul class="skill-bullet-list">
                                    <?php foreach ($interestCard['offered_skills'] as $skillId): ?>
                                        <?php if (isset($skillOptions[$skillId])): ?>
                                            <li><?= e($skillOptions[$skillId]) ?></li>
                                        <?php endif; ?>
                                    <?php endforeach; ?>
                                </ul>
                            <?php endif; ?>
                        </div>
                        <div>
                            <h4>Looking for</h4>
                            <?php if ($interestCard['wanted_skills'] === []): ?>
                                <p class="muted">None listed.</p>
                            <?php else: ?>
                                <ul class="skill-bullet-list">
                                    <?php foreach ($interestCard['wanted_skills'] as $skillId): ?>
                                        <?php if (isset($skillOptions[$skillId])): ?>
                                            <li><?= e($skillOptions[$skillId]) ?></li>
                                        <?php endif; ?>
                                    <?php endforeach; ?>
                                </ul>
                            <?php endif; ?>
                        </div>
                    </div>
                    <dl class="interest-card-details interest-card-collaboration">
                        <div>
                            <dt>How they want to collaborate</dt>
                            <dd><?= e(profile_option_label(PROFILE_COLLABORATION_TYPES, $interestCard['collaboration_type']) ?: 'Not specified') ?></dd>
                        </div>
                        <div>
                            <dt>Time commitment</dt>
                            <dd><?= e(profile_option_label(PROFILE_TIME_COMMITMENTS, $interestCard['time_commitment']) ?: 'Not specified') ?></dd>
                        </div>
                        <div>
                            <dt>Work mode</dt>
                            <dd><?= e(profile_option_label(PROFILE_WORK_MODES, $interestCard['work_mode']) ?: 'Not specified') ?></dd>
                        </div>
                        <?php if ($interestCard['availability'] !== null): ?>
                            <div>
                                <dt>Availability</dt>
                                <dd><?= e($interestCard['availability']) ?></dd>
                            </div>
                        <?php endif; ?>
                    </dl>
                    <?php if ($interestCard['working_preferences'] !== null): ?>
                        <p class="interest-card-preferences"><?= e($interestCard['working_preferences']) ?></p>
                    <?php endif; ?>
                    <?php if ($isOwner): ?>
                        <div class="interest-card-footer">
                            <a class="button interest-card-discover"
                                href="<?= e(app_url('discover.php?open=' . (int) $cardIndex . '#interest-section-' . (int) $cardIndex)) ?>"
                                aria-label="<?= e('Discover people for ' . $interestCard['interest']) ?>">Discover people</a>
                        </div>
                    <?php endif; ?>
                </article>
            <?php endforeach; ?>
        </div>
    <?php endif; ?>
</section>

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
