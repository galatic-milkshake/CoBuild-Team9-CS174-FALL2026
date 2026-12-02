<?php
declare(strict_types=1);

// Requires $cards, $returnPage and $returnQuery from the calling page.
?>
<div class="profile-grid">
    <?php foreach ($cards as $card): ?>
        <?php
        $id = (int) $card['user_id'];
        $name = $card['display_name'];
        $profilePath = 'profile.php?id=' . $id;
        $details = array_filter([
            profile_option_label(PROFILE_COLLABORATION_TYPES, $card['collaboration_type']),
            profile_option_label(PROFILE_TIME_COMMITMENTS, $card['time_commitment']),
            profile_option_label(PROFILE_WORK_MODES, $card['work_mode']),
            $card['campus'],
            $card['city'],
        ]);
        $saved = (bool) $card['is_saved'];
        ?>
        <article class="card" aria-labelledby="candidate-<?= $id ?>" data-profile-card>
            <div class="identity">
                <?= profile_avatar($card['photo_filename'], $name, 'md') ?>
                <h2 id="candidate-<?= $id ?>"><?= e($name) ?></h2>
            </div>
            <?php if ($card['headline']): ?>
                <p><?= e($card['headline']) ?></p>
            <?php endif; ?>
            <?php if ($details !== []): ?>
                <ul class="tag-list">
                    <?php foreach ($details as $detail): ?>
                        <li class="tag"><?= e($detail) ?></li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
            <?php if ($card['offered_skills'] !== []): ?>
                <p><strong>Offers:</strong> <?= e(implode(', ', $card['offered_skills'])) ?></p>
            <?php endif; ?>
            <?php if ($card['interests'] !== []): ?>
                <p><strong>Interests:</strong> <?= e(implode(', ', $card['interests'])) ?></p>
            <?php endif; ?>
            <?php if ($card['reasons'] !== []): ?>
                <h3>Reasons to connect</h3>
                <ul>
                    <?php foreach ($card['reasons'] as $reason): ?>
                        <li><?= e($reason) ?></li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
            <div class="form-actions">
                <a class="button" href="<?= e(app_url($profilePath)) ?>">View profile</a>
                <a class="button button-secondary" href="<?= e(app_url($profilePath . '#connection-heading')) ?>"
                    aria-label="<?= e('Connect with ' . $name) ?>">Connect</a>
                <form
                    class="inline-form save-profile-form"
                    method="post"
                    action="<?= e(app_url('actions/toggle-saved.php')) ?>"
                    data-async-form="save-profile"
                >
                    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                    <input type="hidden" name="target_id" value="<?= $id ?>">
                    <input type="hidden" name="action" value="<?= $saved ? 'unsave' : 'save' ?>">
                    <input type="hidden" name="return_page" value="<?= e($returnPage) ?>">
                    <?php foreach ($returnQuery as $key => $value): ?>
                        <input type="hidden" name="<?= e($key) ?>" value="<?= e($value) ?>">
                    <?php endforeach; ?>
                    <button class="button button-secondary" type="submit"
                        aria-label="<?= e(($saved ? 'Unsave ' : 'Save ') . $name) ?>">
                        <?= $saved ? 'Unsave' : 'Save' ?>
                    </button>
                    <span class="async-status" data-async-status role="status" aria-live="polite"></span>
                </form>
            </div>
        </article>
    <?php endforeach; ?>
</div>
