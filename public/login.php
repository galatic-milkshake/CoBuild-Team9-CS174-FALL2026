<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

$pageTitle = 'Log in';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="auth-layout">
    <section class="card auth-card" aria-labelledby="login-heading">
        <div class="page-header">
            <div>
                <h1 id="login-heading">Log in</h1>
                <p class="muted">Return to your CoBuild workspace.</p>
            </div>
        </div>

        <form class="form auth-form" action="<?= e(app_url('actions/login.php')) ?>" method="post">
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

            <div class="field">
                <label for="password">Password</label>
                <input
                    id="password"
                    name="password"
                    type="password"
                    autocomplete="current-password"
                    required
                >
            </div>

            <div class="form-actions">
                <button class="button" type="submit">Log in</button>
            </div>
        </form>

        <?php require __DIR__ . '/../app/views/partials/linkedin_button.php'; ?>

        <p class="auth-footer"><a href="<?= e(app_url('forgot-password.php')) ?>">Forgot your password?</a></p>
        <p class="auth-footer">New to CoBuild? <a href="<?= e(app_url('register.php')) ?>">Create an account.</a></p>
    </section>
</div>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
