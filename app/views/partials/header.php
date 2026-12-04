<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Provides the shared HTML head and opening page layout.
//
// Usage from a page in public/:
//   $pageTitle = 'Edit profile';                 // optional
//   require __DIR__ . '/../app/views/partials/header.php';
//   ... page content ...
//   require __DIR__ . '/../app/views/partials/footer.php';
$documentTitle = isset($pageTitle) && $pageTitle !== ''
    ? $pageTitle . ' | CoBuild'
    : 'CoBuild';
$stylePath = __DIR__ . '/../../../public/assets/css/style.css';
$styleVersion = is_file($stylePath) ? (string) filemtime($stylePath) : '1';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= e($documentTitle) ?></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<?= e(app_url('assets/css/style.css?v=' . $styleVersion)) ?>">
</head>
<body>
    <a class="skip-link" href="#main-content">Skip to main content</a>
    <?php require __DIR__ . '/navbar.php'; ?>
    <main id="main-content" class="container page">
        <?php require __DIR__ . '/flash.php'; ?>
