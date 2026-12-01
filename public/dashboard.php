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

$flashMessages = consume_flash_messages();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard | CoBuild</title>
</head>
<body>
    <main>
        <h1>Dashboard</h1>

        <?php foreach ($flashMessages as $type => $messages): ?>
            <?php foreach ($messages as $message): ?>
                <p role="alert" data-message-type="<?= e($type) ?>"><?= e($message) ?></p>
            <?php endforeach; ?>
        <?php endforeach; ?>

        <p>Signed in as <?= e($user['email']) ?>.</p>

        <?php require __DIR__ . '/../app/views/partials/dashboard_profile.php'; ?>
        <?php require __DIR__ . '/../app/views/partials/dashboard_discovery.php'; ?>

        <form action="actions/logout.php" method="post">
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
            <button type="submit">Log out</button>
        </form>
    </main>
</body>
</html>
