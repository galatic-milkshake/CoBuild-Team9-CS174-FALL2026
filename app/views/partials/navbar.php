<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Provides the shared navigation menu.
// Add or remove links here when a module is added or cut.
$navIsLoggedIn = is_logged_in();

// A signed-in user without a profile only sees Log out until the profile is saved.
$navNeedsProfile = false;
if ($navIsLoggedIn && isset($pdo) && $pdo instanceof PDO) {
    require_once __DIR__ . '/../../repositories/profile_repository.php';
    $navNeedsProfile = find_profile($pdo, (int) current_user_id()) === null;
}

$navHomePath = $navNeedsProfile ? 'edit-profile.php' : 'dashboard.php';
$navItems = $navNeedsProfile
    ? []
    : ($navIsLoggedIn
    ? [
        'dashboard.php' => 'Dashboard',
        'discover.php' => 'Discover',
        'connections.php' => 'Connections',
        'profile.php' => 'My profile',
    ]
    : [
        'login.php' => 'Log in',
        'register.php' => 'Register',
    ]);
$navCurrentPage = basename((string) ($_SERVER['SCRIPT_NAME'] ?? ''));

// "My profile" is only the current page when viewing your own profile.
$navViewedProfileId = $_GET['id'] ?? '';
if (
    $navCurrentPage === 'profile.php'
    && $navViewedProfileId !== ''
    && $navViewedProfileId !== (string) current_user_id()
) {
    $navCurrentPage = '';
}
?>
<header class="site-header" data-site-header>
    <nav class="container navbar" aria-label="Main navigation">
        <a class="brand" href="<?= e(app_url($navIsLoggedIn ? $navHomePath : '')) ?>"><span class="brand-co">Co</span>Build</a>
        <button
            class="nav-toggle"
            type="button"
            aria-label="Toggle navigation menu"
            aria-expanded="false"
            aria-controls="primary-navigation"
        >
            <span class="nav-toggle-label">Menu</span>
            <span class="nav-toggle-icon" aria-hidden="true"><span></span><span></span><span></span></span>
        </button>
        <ul id="primary-navigation" class="nav-links">
            <?php foreach ($navItems as $navPath => $navLabel): ?>
                <li>
                    <a
                        href="<?= e(app_url($navPath)) ?>"
                        <?= $navCurrentPage === $navPath ? 'aria-current="page"' : '' ?>
                    ><?= e($navLabel) ?></a>
                </li>
            <?php endforeach; ?>
            <?php if ($navIsLoggedIn): ?>
                <li>
                    <form class="inline-form" action="<?= e(app_url('actions/logout.php')) ?>" method="post">
                        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                        <button type="submit" class="link-button">Log out</button>
                    </form>
                </li>
            <?php endif; ?>
        </ul>
    </nav>
</header>
