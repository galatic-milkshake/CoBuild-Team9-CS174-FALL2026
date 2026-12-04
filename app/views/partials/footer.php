<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Provides the shared footer and script imports.
// A page may set $pageScripts = ['assets/js/discovery.js'] before including the header.
$scripts = array_values(array_unique(array_merge(
    ['assets/js/app.js'],
    $pageScripts ?? []
)));
?>
    </main>
    <footer class="site-footer">
        <div class="container">
            <p>CoBuild &middot; CS 174 Team 9 &middot; Fall 2026</p>
        </div>
    </footer>
    <?php foreach ($scripts as $pageScript): ?>
        <?php
        $scriptPath = __DIR__ . '/../../../public/' . (string) $pageScript;
        $scriptVersion = is_file($scriptPath) ? (string) filemtime($scriptPath) : '1';
        ?>
        <script src="<?= e(app_url((string) $pageScript . '?v=' . $scriptVersion)) ?>" defer></script>
    <?php endforeach; ?>
</body>
</html>
