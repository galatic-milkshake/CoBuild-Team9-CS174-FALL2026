<?php
declare(strict_types=1);

// Displays incoming, outgoing, and accepted connections.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/connection_repository.php';
require_once __DIR__ . '/../app/repositories/message_repository.php';
require_once __DIR__ . '/../app/repositories/saved_profile_repository.php';
require_once __DIR__ . '/../app/services/connection_service.php';
require_once __DIR__ . '/../app/services/discovery_service.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$userId = require_login();
require_completed_profile($pdo, $userId);
$incomingRequests = list_incoming_connection_requests($pdo, $userId);
$outgoingRequests = list_outgoing_connection_requests($pdo, $userId);
$acceptedConnections = list_accepted_connections($pdo, $userId);
$savedProfiles = discovery_card_data($pdo, $userId, list_saved_profiles($pdo, $userId));

$pageTitle = 'Connections';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <h1>Connections</h1>
        <p class="muted">Review requests and message people who have accepted your connection.</p>
    </div>
</div>

<section class="card" aria-labelledby="incoming-heading">
    <h2 id="incoming-heading">Incoming requests</h2>
    <?php if ($incomingRequests === []): ?>
        <p class="muted">You do not have any pending incoming requests.</p>
    <?php else: ?>
        <ul class="request-list">
            <?php foreach ($incomingRequests as $request): ?>
                <li class="request-item">
                    <div>
                        <h3>
                            <a href="<?= e(app_url('profile.php?id=' . (int) $request['requester_user_id'])) ?>">
                                <?= e($request['requester_name']) ?>
                            </a>
                        </h3>
                        <p class="request-message"><?= e($request['message']) ?></p>
                    </div>
                    <div class="form-actions">
                        <form class="inline-form" action="<?= e(app_url('actions/respond-request.php')) ?>" method="post">
                            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                            <input type="hidden" name="request_id" value="<?= (int) $request['id'] ?>">
                            <input type="hidden" name="action" value="accept">
                            <button class="button" type="submit">Accept</button>
                        </form>
                        <form class="inline-form" action="<?= e(app_url('actions/respond-request.php')) ?>" method="post">
                            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                            <input type="hidden" name="request_id" value="<?= (int) $request['id'] ?>">
                            <input type="hidden" name="action" value="decline">
                            <button class="button button-secondary" type="submit">Decline</button>
                        </form>
                    </div>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<section class="card" aria-labelledby="outgoing-heading">
    <h2 id="outgoing-heading">Outgoing requests</h2>
    <?php if ($outgoingRequests === []): ?>
        <p class="muted">You do not have any pending outgoing requests.</p>
    <?php else: ?>
        <ul class="request-list">
            <?php foreach ($outgoingRequests as $request): ?>
                <li class="request-item">
                    <div>
                        <h3>
                            <a href="<?= e(app_url('profile.php?id=' . (int) $request['recipient_user_id'])) ?>">
                                <?= e($request['recipient_name']) ?>
                            </a>
                        </h3>
                        <p class="request-message"><?= e($request['message']) ?></p>
                    </div>
                    <form class="inline-form" action="<?= e(app_url('actions/respond-request.php')) ?>" method="post">
                        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                        <input type="hidden" name="request_id" value="<?= (int) $request['id'] ?>">
                        <input type="hidden" name="action" value="cancel">
                        <button class="button button-secondary" type="submit">Cancel request</button>
                    </form>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<section class="card" aria-labelledby="accepted-heading">
    <h2 id="accepted-heading">Accepted connections</h2>
    <?php if ($acceptedConnections === []): ?>
        <p class="muted">Accepted connections will appear here.</p>
        <a class="button button-secondary" href="<?= e(app_url('discover.php')) ?>">Discover people</a>
    <?php else: ?>
        <ul class="request-list">
            <?php foreach ($acceptedConnections as $connection): ?>
                <li class="request-item">
                    <div>
                        <h3>
                            <a href="<?= e(app_url('profile.php?id=' . (int) $connection['other_user_id'])) ?>">
                                <?= e($connection['other_user_name']) ?>
                            </a>
                        </h3>
                    </div>
                    <a class="button" href="<?= e(app_url('conversation.php?user_id=' . (int) $connection['other_user_id'])) ?>">Message</a>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
</section>

<section class="card connections-saved" id="saved-profiles" aria-labelledby="saved-heading">
    <h2 id="saved-heading">Saved profiles</h2>
    <?php if ($savedProfiles === []): ?>
        <p class="muted">You haven’t saved any profiles yet.</p>
        <a class="button button-secondary" href="<?= e(app_url('discover.php')) ?>">Discover people</a>
    <?php else: ?>
        <?php
        $savedGroups = group_saved_profiles($pdo, $userId, $savedProfiles);
        $returnPage = 'connections';
        require __DIR__ . '/../app/views/partials/saved_groups.php';
        ?>
    <?php endif; ?>
</section>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
