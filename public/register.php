<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

$flashMessages = consume_flash_messages();
$oldEmail = (string) ($_SESSION['old_register_email'] ?? '');
unset($_SESSION['old_register_email']);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | CoBuild</title>
</head>
<body>
    <main>
        <h1>Create an account</h1>

        <?php foreach ($flashMessages as $type => $messages): ?>
            <?php foreach ($messages as $message): ?>
                <p role="alert" data-message-type="<?= e($type) ?>"><?= e($message) ?></p>
            <?php endforeach; ?>
        <?php endforeach; ?>

        <form action="actions/register.php" method="post">
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

            <div>
                <label for="email">Email</label>
                <input
                    id="email"
                    name="email"
                    type="email"
                    value="<?= e($oldEmail) ?>"
                    maxlength="255"
                    autocomplete="email"
                    required
                >
            </div>

            <div>
                <label for="password">Password</label>
                <input
                    id="password"
                    name="password"
                    type="password"
                    minlength="8"
                    autocomplete="new-password"
                    required
                >
            </div>

            <div>
                <label for="password-confirmation">Confirm password</label>
                <input
                    id="password-confirmation"
                    name="password_confirmation"
                    type="password"
                    minlength="8"
                    autocomplete="new-password"
                    required
                >
            </div>

            <button type="submit">Register</button>
        </form>

        <p><a href="login.php">Already have an account? Log in.</a></p>
    </main>
</body>
</html>
