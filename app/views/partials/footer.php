<?php
declare(strict_types=1);

// Provides the shared footer and script imports.
// A page may set $pageScripts = ['assets/js/discovery.js'] before including the header.
?>
    </main>
    <footer class="site-footer">
        <div class="container">
            <p>CoBuild &middot; CS 174 Team 9 &middot; Fall 2026</p>
        </div>
    </footer>
    <?php foreach (($pageScripts ?? []) as $pageScript): ?>
        <script src="<?= e(app_url((string) $pageScript)) ?>" defer></script>
    <?php endforeach; ?>
</body>
</html>
