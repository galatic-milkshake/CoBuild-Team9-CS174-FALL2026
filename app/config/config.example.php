<?php
require_once __DIR__ . '/../core/direct_access_guard.php';

// Provides placeholder configuration values for local development.

return [
    'database' => [
        'host' => 'localhost',
        'port' => 3306,
        'name' => 'cobuild',
        'user' => 'your_database_user',
        'password' => 'your_database_password',
        'charset' => 'utf8mb4',
    ],
    'app' => [
        'base_url' => '',
        'public_origin' => 'https://robertnicholson.info',
        'session_name' => 'cobuild_session',
        'secure_cookies' => false,
        'mail_from' => 'noreply@localhost',
    ],
    // Optional "Continue with LinkedIn" button. Leave client_id empty to hide it.
    // Values come from the LinkedIn Developer Portal (Auth tab). redirect_uri must
    // be the full https address of actions/linkedin-callback.php and must match
    // the Redirect URL registered there exactly.
    'linkedin' => [
        'client_id' => '',
        'client_secret' => '',
        'redirect_uri' => 'https://example.com/actions/linkedin-callback.php',
    ],
];
