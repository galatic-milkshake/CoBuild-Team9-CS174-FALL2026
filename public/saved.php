<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/saved_profile_repository.php';
require_once __DIR__ . '/../app/services/discovery_service.php';

$userId = require_discovery_viewer($pdo);
require_completed_profile($pdo, $userId);
$cards = discovery_card_data($pdo, $userId, list_saved_profiles($pdo, $userId));

$returnPage = 'saved';
$returnQuery = [];
$pageTitle = 'Saved profiles';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<h1>Saved profiles</h1>
<p>
    <a href="<?= e(app_url('connections.php')) ?>">Connections</a>
    · <a href="<?= e(app_url('discover.php')) ?>">Discover collaborators</a>
</p>
<?php if ($cards === []): ?>
    <p>You haven’t saved any profiles yet.</p>
<?php else: ?>
    <?php
    $savedGroups = group_saved_profiles($pdo, $userId, $cards);
    require __DIR__ . '/../app/views/partials/saved_groups.php';
    ?>
<?php endif; ?>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
