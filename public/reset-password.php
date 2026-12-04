<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/services/password_reset_service.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

$token = is_string($_GET['token'] ?? null) ? $_GET['token'] : '';
$reset = $token !== '' ? find_valid_password_reset_token($pdo, $token) : null;

$pageTitle = 'Reset password';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="auth-layout">
    <section class="card auth-card" aria-labelledby="reset-password-heading">
        <div class="page-header">
            <div>
                <h1 id="reset-password-heading">Reset your password</h1>
                <p class="muted">Choose a new password for your CoBuild account.</p>
            </div>
        </div>

        <?php if ($reset === null): ?>
            <p>This reset link is invalid or has expired.</p>
            <p><a class="button button-secondary" href="<?= e(app_url('forgot-password.php')) ?>">Request a new link</a></p>
        <?php else: ?>
            <form class="form auth-form" action="<?= e(app_url('actions/reset-password.php')) ?>" method="post">
                <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                <input type="hidden" name="token" value="<?= e($token) ?>">

                <div class="field">
                    <label for="password">New password</label>
                    <input
                        id="password"
                        name="password"
                        type="password"
                        minlength="8"
                        maxlength="72"
                        autocomplete="new-password"
                        required
                    >
                    <span class="field-hint">Use 8–72 characters.</span>
                </div>

                <div class="field">
                    <label for="password-confirmation">Confirm new password</label>
                    <input
                        id="password-confirmation"
                        name="password_confirmation"
                        type="password"
                        minlength="8"
                        maxlength="72"
                        autocomplete="new-password"
                        required
                    >
                </div>

                <div class="form-actions">
                    <button class="button" type="submit">Set new password</button>
                </div>
            </form>
        <?php endif; ?>

        <p class="auth-footer"><a href="<?= e(app_url('login.php')) ?>">Back to log in</a></p>
    </section>
</div>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
