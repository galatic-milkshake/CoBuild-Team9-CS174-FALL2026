<?php
declare(strict_types=1);

// Stops files in app/ from being run as web pages.
//
// The class server (nginx) serves the whole team folder, including app/, and
// ignores .htaccess files, so a browser could request app/bootstrap.php or a
// view partial directly. Every file in app/ loads this guard first. If the
// script the web server started lives inside app/, the request gets a 404.
// Pages in public/ and command-line tests are not affected.

if (PHP_SAPI !== 'cli') {
    $cobuildEntryScript = realpath((string) ($_SERVER['SCRIPT_FILENAME'] ?? ''));
    $cobuildAppDirectory = realpath(dirname(__DIR__));

    if (
        $cobuildEntryScript !== false
        && $cobuildAppDirectory !== false
        && str_starts_with($cobuildEntryScript, $cobuildAppDirectory . DIRECTORY_SEPARATOR)
    ) {
        http_response_code(404);
        header('Content-Type: text/plain; charset=UTF-8');
        echo 'Not found';
        exit;
    }

    unset($cobuildEntryScript, $cobuildAppDirectory);
}
