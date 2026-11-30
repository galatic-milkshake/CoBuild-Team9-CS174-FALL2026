<?php
declare(strict_types=1);

require_once __DIR__ . '/../../app/bootstrap.php';

if (!request_method_is('POST')) {
    abort_request(405, 'Method not allowed.');
}

require_valid_csrf_token();
logout_user();
redirect_to('login.php');
