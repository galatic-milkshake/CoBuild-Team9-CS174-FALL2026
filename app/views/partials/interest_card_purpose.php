<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Requires $interestCard. Shows the card's own mission and vision, if any.
$purposeFields = array_filter([
    'Mission' => trim((string) ($interestCard['mission'] ?? '')),
    'Vision' => trim((string) ($interestCard['vision'] ?? '')),
], static fn (string $text): bool => $text !== '');
?>
<?php if ($purposeFields !== []): ?>
    <dl class="interest-card-purpose">
        <?php foreach ($purposeFields as $purposeLabel => $purposeText): ?>
            <div>
                <dt><?= e($purposeLabel) ?></dt>
                <dd><?= e($purposeText) ?></dd>
            </div>
        <?php endforeach; ?>
    </dl>
<?php endif; ?>
