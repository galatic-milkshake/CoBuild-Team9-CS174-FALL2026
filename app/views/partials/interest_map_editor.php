<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Requires $interestCards and $skillOptions from interest-map.php.
// Optional $interestSuggestions (from discovery_popular_suggestions()) shows the
// tags other students already use, so new cards find matches.
$interestSuggestions = $interestSuggestions ?? ['tags' => []];
// Mission and vision fields appear once their migration has run.
$showMissionFields = interest_cards_have_mission_columns($pdo);

$renderSuggestionChips = static function (array $suggestions, string $attribute, string $intro): void {
    if ($suggestions === []) {
        return;
    }
    ?>
    <div class="suggestion-row">
        <span class="suggestion-intro"><?= e($intro) ?></span>
        <?php foreach ($suggestions as $suggestion): ?>
            <button class="suggestion-chip" type="button" <?= $attribute ?>="<?= e($suggestion['label']) ?>"
                aria-label="<?= e('Use ' . $suggestion['label'] . ', ' . $suggestion['count'] . ' ' . ($suggestion['count'] === 1 ? 'person' : 'people')) ?>">
                <?= e($suggestion['label']) ?>
                <span class="suggestion-count" aria-hidden="true"><?= (int) $suggestion['count'] ?></span>
            </button>
        <?php endforeach; ?>
    </div>
    <?php
};
$renderInterestOptions = static function (array $options, string $selected): void {
    echo '<option value="">Not specified</option>';

    foreach ($options as $optionValue => $optionLabel) {
        printf(
            '<option value="%s"%s>%s</option>',
            e($optionValue),
            (string) $optionValue === $selected ? ' selected' : '',
            e($optionLabel)
        );
    }
};

$renderInterestChoices = static function (string $name, string $idPrefix, array $options, array $selectedIds): void {
    foreach ($options as $optionId => $optionLabel) {
        $inputId = $idPrefix . '-' . $optionId;
        printf(
            '<label class="choice" for="%s" data-skill-name="%s"><input type="checkbox" id="%s" name="%s[]" value="%d"%s> %s</label>',
            e($inputId),
            e($optionLabel),
            e($inputId),
            e($name),
            (int) $optionId,
            in_array((int) $optionId, $selectedIds, true) ? ' checked' : '',
            e($optionLabel)
        );
    }
};

$renderCustomSkillChoices = static function (string $name, array $customSkills): void {
    foreach ($customSkills as $customSkill) {
        if (!is_string($customSkill) || trim($customSkill) === '') {
            continue;
        }
        ?>
        <label class="choice custom-skill-choice" data-custom-skill-item data-skill-name="<?= e($customSkill) ?>">
            <input type="checkbox" data-custom-skill-checkbox checked>
            <span><?= e($customSkill) ?></span>
            <input type="hidden" name="<?= e($name) ?>[]" value="<?= e($customSkill) ?>">
        </label>
        <?php
    }
};

$renderCustomSkillEditor = static function (string $skillField, string $name): void {
    ?>
    <div class="custom-skill-editor" data-custom-skill-editor data-skill-field="<?= e($skillField) ?>">
        <button class="skill-add-toggle" type="button" data-toggle-custom-skill
            aria-expanded="false" aria-label="Add skill">+</button>
        <div class="custom-skill-input-row" data-custom-skill-form hidden>
            <input type="text" data-custom-skill-input maxlength="<?= PROFILE_MAX_SKILL_LENGTH ?>" placeholder="Add another skill">
            <button class="button button-secondary custom-skill-add-button" type="button" data-add-custom-skill>
                Add
            </button>
        </div>
    </div>
    <?php
};
?>
<fieldset class="interest-map-editor-fieldset">
    <legend>Interest Map</legend>
    <p class="muted">Add the things you care about. Each interest can have its own tags, skills and collaboration style.</p>
    <?php if ($interestSuggestions['tags'] !== []): ?>
        <p class="suggestion-tip">
            <strong>Tip:</strong> you are matched with people who share a tag.
            Pick from the suggestions under Tags to find matches right away. The number shows how many people use it.
        </p>
    <?php endif; ?>

    <div class="interest-editor" data-interest-editor
        data-single-card="<?= ($editingSingleCard ?? false) ? 'true' : 'false' ?>">
        <?php foreach ($interestCards as $cardIndex => $card): ?>
            <?php
            $cardPrefix = 'interest_cards[' . $cardIndex . ']';
            $cardIdPrefix = 'interest-card-' . $cardIndex;
            $cardTags = is_array($card['tags'] ?? null) ? $card['tags'] : [];
            $offeredCardSkills = is_array($card['offered_skills'] ?? null)
                ? array_map('intval', $card['offered_skills'])
                : [];
            $wantedCardSkills = is_array($card['wanted_skills'] ?? null)
                ? array_map('intval', $card['wanted_skills'])
                : [];
            $customOfferedSkills = is_array($card['custom_offered_skills'] ?? null) ? $card['custom_offered_skills'] : [];
            $customWantedSkills = is_array($card['custom_wanted_skills'] ?? null) ? $card['custom_wanted_skills'] : [];
            ?>
            <article class="interest-editor-card" data-interest-card data-card-index="<?= $cardIndex ?>">
                <div class="interest-editor-card-header">
                    <p class="interest-card-kicker">Interest <?= e(str_pad((string) ($cardIndex + 1), 2, '0', STR_PAD_LEFT)) ?></p>
                    <?php if (!($addingNew ?? false)): ?>
                        <button class="button button-quiet" type="button" data-remove-interest>Remove</button>
                    <?php endif; ?>
                </div>

                <div class="field">
                    <label for="<?= e($cardIdPrefix) ?>-interest">Interest</label>
                    <input id="<?= e($cardIdPrefix) ?>-interest" type="text"
                        name="<?= e($cardPrefix) ?>[interest]" maxlength="<?= PROFILE_MAX_INTEREST_LENGTH ?>"
                        placeholder="e.g. Payments app for student clubs"
                        value="<?= e($card['interest'] ?? '') ?>">
                </div>

                <?php if ($showMissionFields): ?>
                    <div class="field">
                        <label for="<?= e($cardIdPrefix) ?>-mission">Mission</label>
                        <textarea id="<?= e($cardIdPrefix) ?>-mission" maxlength="2000"
                            name="<?= e($cardPrefix) ?>[mission]"><?= e($card['mission'] ?? '') ?></textarea>
                        <span class="field-hint">What do you want to build or do for this interest right now?</span>
                    </div>

                    <div class="field">
                        <label for="<?= e($cardIdPrefix) ?>-vision">Vision</label>
                        <textarea id="<?= e($cardIdPrefix) ?>-vision" maxlength="2000"
                            name="<?= e($cardPrefix) ?>[vision]"><?= e($card['vision'] ?? '') ?></textarea>
                        <span class="field-hint">Where do you want it to go in the long run?</span>
                    </div>
                <?php endif; ?>

                <div class="tag-editor" data-tag-editor>
                    <div class="field-label-row">
                        <span class="field-label">Tags</span>
                        <span class="field-hint">Add short keywords that help people understand this interest.</span>
                    </div>
                    <div class="tag-list tag-editor-list" data-tag-list>
                        <?php foreach ($cardTags as $tag): ?>
                            <span class="tag tag-editable">
                                <span><?= e($tag) ?></span>
                                <button type="button" data-remove-tag aria-label="<?= e('Remove tag ' . $tag) ?>">&times;</button>
                                <input type="hidden" name="<?= e($cardPrefix) ?>[tags][]" value="<?= e($tag) ?>">
                            </span>
                        <?php endforeach; ?>
                    </div>
                    <div class="tag-input-row">
                        <input type="text" data-tag-input maxlength="<?= PROFILE_MAX_TAG_LENGTH ?>" placeholder="Type a tag">
                        <button class="button button-secondary" type="button" data-add-tag>Add tag</button>
                    </div>
                    <?php $renderSuggestionChips($interestSuggestions['tags'], 'data-suggest-tag', 'Tags with matches:'); ?>
                </div>

                <div class="interest-editor-section">
                    <h3>Skills offered</h3>
                    <div class="choice-grid" data-skill-grid="custom_offered_skills">
                        <?php $renderInterestChoices($cardPrefix . '[offered_skills]', $cardIdPrefix . '-offered', $skillOptions, $offeredCardSkills); ?>
                        <?php $renderCustomSkillChoices($cardPrefix . '[custom_offered_skills]', $customOfferedSkills); ?>
                        <?php $renderCustomSkillEditor('custom_offered_skills', $cardPrefix . '[custom_offered_skills]'); ?>
                    </div>
                    <h3 class="skill-section-heading">Looking for</h3>
                    <div class="choice-grid" data-skill-grid="custom_wanted_skills">
                        <?php $renderInterestChoices($cardPrefix . '[wanted_skills]', $cardIdPrefix . '-wanted', $skillOptions, $wantedCardSkills); ?>
                        <?php $renderCustomSkillChoices($cardPrefix . '[custom_wanted_skills]', $customWantedSkills); ?>
                        <?php $renderCustomSkillEditor('custom_wanted_skills', $cardPrefix . '[custom_wanted_skills]'); ?>
                    </div>
                </div>

                <div class="interest-editor-section interest-editor-collaboration">
                    <h3>How you want to collaborate</h3>
                    <div class="field-row">
                        <div class="field">
                            <label for="<?= e($cardIdPrefix) ?>-collaboration">Looking for</label>
                            <select id="<?= e($cardIdPrefix) ?>-collaboration" name="<?= e($cardPrefix) ?>[collaboration_type]">
                                <?php $renderInterestOptions(PROFILE_COLLABORATION_TYPES, (string) ($card['collaboration_type'] ?? '')); ?>
                            </select>
                        </div>
                        <div class="field">
                            <label for="<?= e($cardIdPrefix) ?>-time">Time commitment</label>
                            <select id="<?= e($cardIdPrefix) ?>-time" name="<?= e($cardPrefix) ?>[time_commitment]">
                                <?php $renderInterestOptions(PROFILE_TIME_COMMITMENTS, (string) ($card['time_commitment'] ?? '')); ?>
                            </select>
                        </div>
                    </div>
                    <div class="field-row">
                        <div class="field">
                            <label for="<?= e($cardIdPrefix) ?>-mode">Work mode</label>
                            <select id="<?= e($cardIdPrefix) ?>-mode" name="<?= e($cardPrefix) ?>[work_mode]">
                                <?php $renderInterestOptions(PROFILE_WORK_MODES, (string) ($card['work_mode'] ?? '')); ?>
                            </select>
                        </div>
                        <div class="field">
                            <label for="<?= e($cardIdPrefix) ?>-availability">Availability</label>
                            <input id="<?= e($cardIdPrefix) ?>-availability" type="text" maxlength="255"
                                name="<?= e($cardPrefix) ?>[availability]" value="<?= e($card['availability'] ?? '') ?>">
                        </div>
                    </div>
                    <div class="field">
                        <label for="<?= e($cardIdPrefix) ?>-preferences">Working preferences</label>
                        <textarea id="<?= e($cardIdPrefix) ?>-preferences" maxlength="2000"
                            name="<?= e($cardPrefix) ?>[working_preferences]"><?= e($card['working_preferences'] ?? '') ?></textarea>
                    </div>
                </div>
            </article>
        <?php endforeach; ?>
    </div>

    <?php if (!($editingSingleCard ?? false)): ?>
        <button class="button button-secondary add-interest-button" type="button" data-add-interest>
            Add interest
        </button>
    <?php endif; ?>
</fieldset>
