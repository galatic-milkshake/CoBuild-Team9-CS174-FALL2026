<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

$pageTitle = 'Forgot password';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="auth-layout">
    <section class="card auth-card" aria-labelledby="forgot-password-heading">
        <div class="page-header">
            <div>
                <h1 id="forgot-password-heading">Forgot your password?</h1>
                <p class="muted">Enter your email and we’ll send you a secure reset link.</p>
            </div>
        </div>

        <form class="form auth-form" action="<?= e(app_url('actions/request-password-reset.php')) ?>" method="post">
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

            <div class="field">
                <label for="email">Email</label>
                <input
                    id="email"
                    name="email"
                    type="email"
                    maxlength="255"
                    autocomplete="email"
                    required
                >
            </div>

            <div class="form-actions">
                <button class="button" type="submit">Send reset link</button>
            </div>
        </form>

        <p class="auth-footer"><a href="<?= e(app_url('login.php')) ?>">Back to log in</a></p>
    </section>
</div>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
