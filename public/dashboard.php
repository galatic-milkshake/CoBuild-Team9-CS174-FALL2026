<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/user_repository.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';
require_once __DIR__ . '/../app/services/dashboard_service.php';

$userId = require_login();
$user = find_user_by_id($pdo, $userId);

if ($user === null || !(bool) $user['is_active']) {
    logout_user();
    redirect_to('login.php');
}

require_completed_profile($pdo, $userId);

$profile = find_profile($pdo, $userId);
$dashboard = build_dashboard($pdo, $userId, $profile);
$counts = $dashboard['counts'];
$checklist = $dashboard['checklist'];
$checklistDone = count(array_filter($checklist, static fn (array $item): bool => $item['done']));
$checklistPercent = (int) round(100 * $checklistDone / max(count($checklist), 1));
$plural = static fn (int $count, string $one, string $many): string => $count . ' ' . ($count === 1 ? $one : $many);

$pageTitle = 'Dashboard';
require __DIR__ . '/../app/views/partials/header.php';
?>
<header class="dashboard-greeting">
    <div class="dashboard-greeting-identity">
        <?= profile_avatar_html($profile, 'lg') ?>
        <div>
        <p class="profile-intro-kicker">Dashboard</p>
        <h1>Hi, <?= e($profile['display_name']) ?></h1>
        <?php if ($profile['headline'] !== null): ?>
            <p class="muted"><?= e($profile['headline']) ?></p>
        <?php endif; ?>
        </div>
    </div>
    <ul class="dashboard-stats" aria-label="Your activity">
        <li>
            <a href="<?= e(app_url('connections.php')) ?>">
                <span class="dashboard-stat-value"><?= $counts['connections'] ?></span>
                <span class="dashboard-stat-label"><?= $counts['connections'] === 1 ? 'Connection' : 'Connections' ?></span>
            </a>
        </li>
        <li>
            <a href="<?= e(app_url('connections.php#saved-profiles')) ?>">
                <span class="dashboard-stat-value"><?= $counts['saved'] ?></span>
                <span class="dashboard-stat-label">Saved</span>
            </a>
        </li>
        <li>
            <a href="<?= e(app_url('connections.php')) ?>">
                <span class="dashboard-stat-value"><?= $counts['requests'] ?></span>
                <span class="dashboard-stat-label"><?= $counts['requests'] === 1 ? 'Request' : 'Requests' ?></span>
            </a>
        </li>
        <li>
            <a href="<?= e(app_url('connections.php')) ?>">
                <span class="dashboard-stat-value"><?= $counts['unread'] ?></span>
                <span class="dashboard-stat-label">Unread</span>
            </a>
        </li>
    </ul>
</header>

<div class="dashboard-layout">
    <div class="dashboard-main">
        <section class="card dashboard-section" aria-labelledby="attention-heading">
            <h2 id="attention-heading">Needs your attention</h2>

            <?php if ($dashboard['incoming_requests'] === [] && $dashboard['unread_conversations'] === []): ?>
                <p class="muted">You're all caught up. No pending requests or unread messages.</p>
            <?php else: ?>
                <ul class="request-list">
                    <?php foreach ($dashboard['incoming_requests'] as $request): ?>
                        <li class="request-item">
                            <div>
                                <p class="dashboard-item-kicker">Connection request</p>
                                <h3>
                                    <a href="<?= e(app_url('profile.php?id=' . (int) $request['requester_user_id'])) ?>">
                                        <?= e($request['requester_name']) ?>
                                    </a>
                                </h3>
                                <?php if (trim((string) $request['message']) !== ''): ?>
                                    <p class="request-message dashboard-snippet"><?= e($request['message']) ?></p>
                                <?php endif; ?>
                            </div>
                            <div class="form-actions">
                                <?php foreach (['accept' => ['Accept', 'button'], 'decline' => ['Decline', 'button button-secondary']] as $responseAction => [$responseLabel, $responseClass]): ?>
                                    <form class="inline-form" action="<?= e(app_url('actions/respond-request.php')) ?>" method="post">
                                        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                                        <input type="hidden" name="request_id" value="<?= (int) $request['id'] ?>">
                                        <input type="hidden" name="action" value="<?= e($responseAction) ?>">
                                        <input type="hidden" name="return_to" value="dashboard">
                                        <button class="<?= e($responseClass) ?>" type="submit"
                                            aria-label="<?= e($responseLabel . ' request from ' . $request['requester_name']) ?>"><?= e($responseLabel) ?></button>
                                    </form>
                                <?php endforeach; ?>
                            </div>
                        </li>
                    <?php endforeach; ?>

                    <?php foreach ($dashboard['unread_conversations'] as $conversation): ?>
                        <?php $unread = (int) $conversation['unread_count']; ?>
                        <li class="request-item">
                            <div>
                                <p class="dashboard-item-kicker"><?= e($plural($unread, 'unread message', 'unread messages')) ?></p>
                                <h3><?= e($conversation['other_user_name']) ?></h3>
                                <p class="request-message dashboard-snippet"><?= e((string) $conversation['latest_unread_body']) ?></p>
                            </div>
                            <div class="form-actions">
                                <a class="button" href="<?= e(app_url('conversation.php?id=' . (int) $conversation['id'])) ?>"
                                    aria-label="<?= e('Reply to ' . $conversation['other_user_name']) ?>">Reply</a>
                            </div>
                        </li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </section>

        <section class="card dashboard-section" aria-labelledby="matches-heading">
            <div class="section-heading">
                <h2 id="matches-heading">Top matches for you</h2>
                <a href="<?= e(app_url('discover.php')) ?>">See all in Discover</a>
            </div>

            <?php if (!$dashboard['has_interest_map']): ?>
                <p class="muted">Add interests to your Interest Map and we'll show the people who match you best.</p>
                <p><a class="button" href="<?= e(app_url('interest-map.php')) ?>">Build your Interest Map</a></p>
            <?php elseif ($dashboard['top_matches'] === []): ?>
                <p class="muted">No matches yet. Try adding more tags to your interests, or browse categories in Discover.</p>
            <?php else: ?>
                <ul class="dashboard-match-list">
                    <?php foreach ($dashboard['top_matches'] as $match): ?>
                        <?php
                        $matchId = (int) $match['user_id'];
                        $matchSignal = $match['discovery_match']['signals'][0] ?? null;
                        ?>
                        <li class="dashboard-match" style="--match-color: <?= $match['matched_colour'] ?>">
                            <?= profile_avatar_html($match, 'md') ?>
                            <div class="dashboard-match-body">
                                <h3><?= e($match['display_name']) ?></h3>
                                <?php if ($match['headline'] !== null && $match['headline'] !== ''): ?>
                                    <p class="dashboard-match-headline"><?= e($match['headline']) ?></p>
                                <?php endif; ?>
                                <p class="dashboard-match-reason">
                                    Matches your <strong><?= e($match['matched_interest']) ?></strong>
                                    <?php if ($matchSignal !== null): ?>
                                        <span class="muted">· <?= e($matchSignal) ?></span>
                                    <?php endif; ?>
                                </p>
                            </div>
                            <div class="dashboard-match-actions">
                                <a class="button button-secondary" href="<?= e(app_url('profile.php?id=' . $matchId)) ?>"
                                    aria-label="<?= e('View profile of ' . $match['display_name']) ?>">View profile</a>
                                <a class="button" href="<?= e(app_url('profile.php?id=' . $matchId . '#connection-heading')) ?>"
                                    aria-label="<?= e('Connect with ' . $match['display_name']) ?>">Connect</a>
                            </div>
                        </li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </section>
    </div>

    <aside class="dashboard-side">
        <section class="card dashboard-section" aria-labelledby="strength-heading">
            <h2 id="strength-heading">Profile strength</h2>
            <div class="dashboard-progress" role="progressbar" aria-valuemin="0" aria-valuemax="100"
                aria-valuenow="<?= $checklistPercent ?>" aria-label="Profile strength">
                <span style="width: <?= $checklistPercent ?>%"></span>
            </div>
            <p class="dashboard-progress-label">
                <strong><?= $checklistPercent ?>%</strong>
                <span class="muted">· <?= $checklistDone ?> of <?= count($checklist) ?> done</span>
            </p>

            <?php if ($checklistDone === count($checklist)): ?>
                <p class="muted">Your profile is complete. Nice work.</p>
            <?php endif; ?>

            <ul class="dashboard-checklist">
                <?php foreach ($checklist as $item): ?>
                    <li class="<?= $item['done'] ? 'is-done' : '' ?>">
                        <span class="dashboard-check" aria-hidden="true"><?= $item['done'] ? '✓' : '' ?></span>
                        <span>
                            <?php if ($item['done']): ?>
                                <span class="dashboard-check-label"><?= e($item['label']) ?></span>
                                <span class="visually-hidden">(done)</span>
                            <?php else: ?>
                                <a class="dashboard-check-label" href="<?= e(app_url($item['href'])) ?>"><?= e($item['label']) ?></a>
                                <span class="dashboard-check-hint"><?= e($item['hint']) ?></span>
                            <?php endif; ?>
                        </span>
                    </li>
                <?php endforeach; ?>
            </ul>

            <p class="dashboard-side-links">
                <a href="<?= e(app_url('profile.php')) ?>">View my profile</a>
                <a href="<?= e(app_url('edit-profile.php')) ?>">Edit profile</a>
            </p>
        </section>
    </aside>
</div>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
