<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Displays success and error notifications.
// Messages are set with set_flash_message('success' | 'error' | 'info', $text)
// and are removed from the session once they are shown.
$flashGroups = consume_flash_messages();
?>
<?php if ($flashGroups !== []): ?>
    <div class="flash-list">
        <?php foreach ($flashGroups as $flashType => $flashMessages): ?>
            <?php foreach ((array) $flashMessages as $flashMessage): ?>
                <p
                    class="flash flash-<?= e($flashType) ?>"
                    role="<?= $flashType === 'error' ? 'alert' : 'status' ?>"
                ><?= e($flashMessage) ?></p>
            <?php endforeach; ?>
        <?php endforeach; ?>
    </div>
<?php endif; ?>
