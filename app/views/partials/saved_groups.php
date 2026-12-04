<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Requires $savedGroups (from group_saved_profiles()), $returnPage, $pdo and $userId.
// Shows saved profiles under the interest or category they were saved for.
// People in "Other saved profiles" get a form to move them into a group.
$returnQuery = [];
$savedForLabel = null;
$canMoveSaved = saved_profile_groups_available($pdo);
$savedGroupChoices = $canMoveSaved ? saved_group_choices($pdo, $userId) : [];

$renderMoveForm = static function (array $card) use ($savedGroupChoices, $returnPage): void {
    $id = (int) $card['user_id'];
    $formId = 'saved-move-' . $id;
    ?>
    <form class="form saved-move-form" method="post" action="<?= e(app_url('actions/move-saved.php')) ?>"
        aria-label="<?= e('Choose a group for ' . $card['display_name']) ?>">
        <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
        <input type="hidden" name="target_id" value="<?= $id ?>">
        <input type="hidden" name="return_page" value="<?= e($returnPage) ?>">
        <p class="saved-move-title">Which group is <?= e($card['display_name']) ?> for?</p>
        <div class="saved-move-fields">
            <div class="field">
                <label for="<?= e($formId) ?>-existing">Existing group</label>
                <select id="<?= e($formId) ?>-existing" name="saved_for">
                    <option value="">Choose a group…</option>
                    <?php foreach ($savedGroupChoices as $choice): ?>
                        <option value="<?= e($choice) ?>"><?= e($choice) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="field">
                <label for="<?= e($formId) ?>-new">or create a new group</label>
                <input id="<?= e($formId) ?>-new" type="text" name="new_group"
                    maxlength="100" placeholder="e.g. Hackathon teammates">
            </div>
        </div>
        <button class="button button-secondary" type="submit">Move</button>
    </form>
    <?php
};
?>
<?php
// Each interest keeps its own accent colour (see interest_accent_colour()).
$folderColours = saved_folder_colours($pdo, $userId, $savedGroups);
?>
<div class="saved-folders" data-carousel-root data-remove-on-unsave>
    <?php foreach ($savedGroups as $groupIndex => $savedGroup): ?>
        <?php
        $groupHeadingId = 'saved-group-' . $groupIndex;
        $folderColour = $folderColours[$savedGroup['label']] ?? 'var(--color-muted)';
        $peopleCount = count($savedGroup['cards']);
        ?>
        <details class="discovery-interest-section saved-folder" style="--folder-color: <?= $folderColour ?>"
            <?= count($savedGroups) === 1 ? 'open' : '' ?> aria-labelledby="<?= e($groupHeadingId) ?>">
            <summary class="discovery-interest-summary saved-folder-summary">
                <span class="discovery-interest-summary-content">
                    <span class="saved-folder-tab">
                        <svg aria-hidden="true" focusable="false" width="16" height="16" viewBox="0 0 24 24">
                            <path fill="currentColor" d="M3 6.5A2.5 2.5 0 0 1 5.5 4h4.1c.6 0 1.2.3 1.6.7L12.6 6h5.9A2.5 2.5 0 0 1 21 8.5v9a2.5 2.5 0 0 1-2.5 2.5h-13A2.5 2.5 0 0 1 3 17.5z"/>
                        </svg>
                        <?= $savedGroup['is_interest'] ? 'Your interest' : ($savedGroup['is_other'] ? 'Not sorted yet' : 'Your group') ?>
                    </span>
                    <span class="discovery-interest-title" id="<?= e($groupHeadingId) ?>"><?= e($savedGroup['label']) ?></span>
                    <span class="saved-folder-count"><?= $peopleCount ?> <?= $peopleCount === 1 ? 'person' : 'people' ?></span>
                </span>
            </summary>

            <div class="discovery-interest-content">
                <?php if ($savedGroup['is_other'] && $canMoveSaved): ?>
                    <p class="saved-group-hint">
                        These people don’t fit one of your groups yet. Put each one in an existing
                        group, or create a new one.
                    </p>
                <?php endif; ?>
                <?php
                $cards = $savedGroup['cards'];
                $cardIdSuffix = 'saved-' . $groupIndex;
                $renderCardExtra = $savedGroup['is_other'] && $canMoveSaved ? $renderMoveForm : null;
                require __DIR__ . '/discovery_cards.php';
                ?>
            </div>
        </details>
    <?php endforeach; ?>
</div>
<?php $renderCardExtra = null; ?>
