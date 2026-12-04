<?php
declare(strict_types=1);

// Starts "Continue with LinkedIn": sends the browser to LinkedIn's sign-in page.
require_once __DIR__ . '/../../app/bootstrap.php';
require_once __DIR__ . '/../../app/services/linkedin_service.php';

if (is_logged_in()) {
    redirect_to('dashboard.php');
}

if (!linkedin_is_enabled()) {
    set_flash_message('error', 'LinkedIn sign-in is not available right now.');
    redirect_to('login.php');
}

header('Location: ' . linkedin_authorization_url());
exit;
