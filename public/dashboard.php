<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/user_repository.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_service.php';

$userId = require_login();
$user = find_user_by_id($pdo, $userId);

if ($user === null || !(bool) $user['is_active']) {
    logout_user();
    redirect_to('login.php');
}

require_completed_profile($pdo, $userId);

$pageTitle = 'Dashboard';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="page-header">
    <div>
        <h1>Dashboard</h1>
        <p class="muted">Manage your profile and get ready to meet your next collaborator.</p>
    </div>
</div>

<section class="card dashboard-welcome" aria-labelledby="account-heading">
    <h2 id="account-heading">Welcome back</h2>
    <p>Signed in as <strong><?= e($user['email']) ?></strong>.</p>
</section>

<?php require __DIR__ . '/../app/views/partials/dashboard_profile.php'; ?>
<?php require __DIR__ . '/../app/views/partials/dashboard_discovery.php'; ?>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
