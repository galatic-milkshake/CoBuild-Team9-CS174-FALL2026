<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

$oldEmail = (string) ($_SESSION['old_register_email'] ?? '');
unset($_SESSION['old_register_email']);

$pageTitle = 'Create an account';
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="auth-layout">
    <section class="card auth-card" aria-labelledby="register-heading">
        <div class="page-header">
            <div>
                <h1 id="register-heading">Create an account</h1>
                <p class="muted">Set up your CoBuild account and start finding collaborators.</p>
            </div>
        </div>

        <form class="form auth-form" action="<?= e(app_url('actions/register.php')) ?>" method="post">
            <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">

            <div class="field">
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

            <div class="field">
                <label for="password">Password</label>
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
                <label for="password-confirmation">Confirm password</label>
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
                <button class="button" type="submit">Create account</button>
            </div>
        </form>

        <?php require __DIR__ . '/../app/views/partials/linkedin_button.php'; ?>

        <p class="auth-footer">Already have an account? <a href="<?= e(app_url('login.php')) ?>">Log in.</a></p>
    </section>
</div>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
