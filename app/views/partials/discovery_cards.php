<?php
declare(strict_types=1);

require_once __DIR__ . '/../../core/direct_access_guard.php';

// Requires $cards, $returnPage and $returnQuery from the calling page.
// Optional $savedForLabel: the interest these cards are shown under. It is the
// default project in the "Save for which project?" dialog, and is used as is
// when JavaScript is off.
$savedForLabel = $savedForLabel ?? null;
// Optional $renderCardExtra(array $card): extra controls shown under a card's buttons.
$renderCardExtra = $renderCardExtra ?? null;
?>
<div class="profile-grid">
    <?php foreach ($cards as $card): ?>
        <?php
        $id = (int) $card['user_id'];
        $name = $card['display_name'];
        $profilePath = 'profile.php?id=' . $id;
        $modalId = 'profile-detail-' . $id . '-' . ($cardIdSuffix ?? 'default');
        $modalHeadingId = $modalId . '-heading';
        $candidateHeadingId = 'candidate-' . $id . '-' . ($cardIdSuffix ?? 'default');
        // Matches the "Area / school" label: city first, then campus.
        $areaSchool = implode(' · ', array_filter([$card['city'], $card['campus']]));
        $timeCommitment = profile_option_label(PROFILE_TIME_COMMITMENTS, $card['time_commitment']);
        $interestCards = $card['interest_cards'] ?? [];
        $saved = (bool) $card['is_saved'];
        $discoveryMatch = $card['discovery_match'] ?? null;
        // The Interest Map card this match came from, e.g. "Payments tool for student clubs".
        $project = is_array($discoveryMatch['project'] ?? null) && $discoveryMatch['project']['title'] !== ''
            ? $discoveryMatch['project']
            : null;
        ?>
        <article class="card discovery-card" aria-labelledby="<?= e($candidateHeadingId) ?>" data-profile-card
            data-user-id="<?= $id ?>">
            <div class="discovery-card-identity">
                <?= profile_avatar_html($card, 'md') ?>
                <div class="discovery-card-title">
                    <h2 id="<?= e($candidateHeadingId) ?>"><?= e($name) ?></h2>
                    <?php if ($project !== null): ?>
                        <p class="discovery-card-project"><?= e($project['title']) ?></p>
                    <?php endif; ?>
                </div>
            </div>

            <dl class="discovery-summary">
                <div>
                    <dt>Area / school</dt>
                    <dd><?= e($areaSchool !== '' ? $areaSchool : 'Not listed') ?></dd>
                </div>
                <?php if ($project !== null): ?>
                    <div>
                        <dt>Project tags</dt>
                        <dd>
                            <?php if ($project['tags'] !== []): ?>
                                <ul class="tag-list" aria-label="<?= e('Tags for ' . $project['title']) ?>">
                                    <?php foreach ($project['tags'] as $tag): ?>
                                        <li class="tag"><?= e($tag) ?></li>
                                    <?php endforeach; ?>
                                </ul>
                            <?php else: ?>
                                <span class="muted">None listed</span>
                            <?php endif; ?>
                        </dd>
                    </div>
                <?php else: ?>
                <div>
                    <dt>Interest</dt>
                    <dd>
                        <?php if ($card['interests'] !== []): ?>
                            <ul class="tag-list" aria-label="Interests">
                                <?php foreach ($card['interests'] as $interest): ?>
                                    <li class="tag"><?= e($interest) ?></li>
                                <?php endforeach; ?>
                            </ul>
                        <?php else: ?>
                            <span class="muted">None listed</span>
                        <?php endif; ?>
                    </dd>
                </div>
                <?php endif; ?>
                <div>
                    <dt>Time commitment</dt>
                    <dd><?= e($timeCommitment !== '' ? $timeCommitment : 'Not listed') ?></dd>
                </div>
                <?php if (is_array($discoveryMatch) && $discoveryMatch['signals'] !== []): ?>
                    <div>
                        <dt>Why this match</dt>
                        <dd>
                            <ul class="match-signal-list">
                                <?php foreach ($discoveryMatch['signals'] as $signal): ?>
                                    <li><?= e($signal) ?></li>
                                <?php endforeach; ?>
                            </ul>
                        </dd>
                    </div>
                <?php endif; ?>
            </dl>

            <div class="form-actions discovery-actions">
                <a class="button" href="<?= e(app_url($profilePath)) ?>"
                    data-profile-modal-trigger data-modal-target="#<?= e($modalId) ?>">View profile</a>
                <a class="button button-secondary" href="<?= e(app_url($profilePath . '#connection-heading')) ?>"
                    aria-label="<?= e('Connect with ' . $name) ?>">Connect</a>
                <form
                    class="inline-form save-profile-form"
                    method="post"
                    action="<?= e(app_url('actions/toggle-saved.php')) ?>"
                    data-async-form="save-profile"
                    data-ask-groups
                >
                    <input type="hidden" name="csrf_token" value="<?= e(csrf_token()) ?>">
                    <input type="hidden" name="target_id" value="<?= $id ?>">
                    <input type="hidden" name="action" value="<?= $saved ? 'unsave' : 'save' ?>">
                    <?php if ($savedForLabel !== null && $savedForLabel !== ''): ?>
                        <input type="hidden" name="groups[]" value="<?= e($savedForLabel) ?>" data-default-group>
                    <?php endif; ?>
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

            <?php if (is_callable($renderCardExtra)) {
                $renderCardExtra($card);
            } ?>

            <dialog class="profile-modal" id="<?= e($modalId) ?>" aria-labelledby="<?= e($modalHeadingId) ?>">
                <div class="profile-modal-content">
                    <div class="profile-modal-header">
                        <?= profile_avatar_html($card, 'lg') ?>
                        <div class="profile-modal-title">
                            <p class="profile-modal-kicker">Profile details</p>
                            <h2 id="<?= e($modalHeadingId) ?>"><?= e($name) ?></h2>
                            <?php if ($card['headline']): ?>
                                <p class="profile-headline"><?= e($card['headline']) ?></p>
                            <?php endif; ?>
                        </div>
                        <button class="profile-modal-close" type="button" data-profile-modal-close
                            aria-label="Close profile details">&times;</button>
                    </div>

                    <dl class="profile-modal-summary">
                        <div>
                            <dt>Area / school</dt>
                            <dd><?= e($areaSchool !== '' ? $areaSchool : 'Not listed') ?></dd>
                        </div>
                        <div>
                            <dt>Time commitment</dt>
                            <dd><?= e($timeCommitment !== '' ? $timeCommitment : 'Not listed') ?></dd>
                        </div>
                        <div>
                            <dt>Work mode</dt>
                            <dd><?= e(profile_option_label(PROFILE_WORK_MODES, $card['work_mode']) ?: 'Not listed') ?></dd>
                        </div>
                    </dl>

                    <section aria-labelledby="<?= e($modalId) ?>-interests-heading">
                        <div class="section-heading">
                            <div>
                                <h3 id="<?= e($modalId) ?>-interests-heading">Interest map</h3>
                                <p class="muted">One detail card for each listed interest.</p>
                            </div>
                            <?php if ($interestCards !== []): ?>
                                <span class="interest-count"><?= count($interestCards) ?>
                                    <?= count($interestCards) === 1 ? 'interest' : 'interests' ?></span>
                            <?php endif; ?>
                        </div>

                        <?php if ($interestCards === []): ?>
                            <p class="muted">No interests listed yet.</p>
                        <?php else: ?>
                            <div class="interest-card-grid">
                                <?php $interestNumber = 0; ?>
                                <?php foreach ($interestCards as $interestIndex => $interestCard): ?>
                                    <?php $interestNumber++; ?>
                                    <?php $interestHeadingId = $modalId . '-interest-' . $interestIndex; ?>
                                    <article class="interest-card" aria-labelledby="<?= e($interestHeadingId) ?>">
                                        <p class="interest-card-kicker">Interest <?= e(str_pad((string) $interestNumber, 2, '0', STR_PAD_LEFT)) ?></p>
                                        <h4 id="<?= e($interestHeadingId) ?>"><?= e($interestCard['interest']) ?></h4>
                                        <?php if ($interestCard['tags'] !== []): ?>
                                            <ul class="tag-list" aria-label="Tags for this interest">
                                                <?php foreach ($interestCard['tags'] as $tag): ?>
                                                    <li class="tag"><?= e($tag) ?></li>
                                                <?php endforeach; ?>
                                            </ul>
                                        <?php endif; ?>
                                        <?php require __DIR__ . '/interest_card_purpose.php'; ?>
                                        <dl class="interest-card-details">
                                            <div>
                                                <dt>How they want to collaborate</dt>
                                                <dd><?= e(profile_option_label(PROFILE_COLLABORATION_TYPES, $interestCard['collaboration_type']) ?: 'Not specified') ?></dd>
                                            </div>
                                            <div>
                                                <dt>Time commitment</dt>
                                                <dd><?= e(profile_option_label(PROFILE_TIME_COMMITMENTS, $interestCard['time_commitment']) ?: 'Not specified') ?></dd>
                                            </div>
                                            <div>
                                                <dt>Work mode</dt>
                                                <dd><?= e(profile_option_label(PROFILE_WORK_MODES, $interestCard['work_mode']) ?: 'Not specified') ?></dd>
                                            </div>
                                        </dl>
                                        <div class="interest-card-skills">
                                            <div>
                                                <h4>Skills offered</h4>
                                                <?php if ($interestCard['offered_skill_names'] === []): ?>
                                                    <p>None listed</p>
                                                <?php else: ?>
                                                    <ul class="skill-bullet-list">
                                                        <?php foreach ($interestCard['offered_skill_names'] as $skillName): ?>
                                                            <li><?= e($skillName) ?></li>
                                                        <?php endforeach; ?>
                                                    </ul>
                                                <?php endif; ?>
                                            </div>
                                            <div>
                                                <h4>Looking for</h4>
                                                <?php if ($interestCard['wanted_skill_names'] === []): ?>
                                                    <p>None listed</p>
                                                <?php else: ?>
                                                    <ul class="skill-bullet-list">
                                                        <?php foreach ($interestCard['wanted_skill_names'] as $skillName): ?>
                                                            <li><?= e($skillName) ?></li>
                                                        <?php endforeach; ?>
                                                    </ul>
                                                <?php endif; ?>
                                            </div>
                                        </div>
                                    </article>
                                <?php endforeach; ?>
                            </div>
                        <?php endif; ?>
                    </section>

                    <?php
                    $reasons = is_array($discoveryMatch['signals'] ?? null)
                        ? array_merge($discoveryMatch['signals'], $card['reasons'])
                        : $card['reasons'];
                    ?>
                    <?php if ($reasons !== []): ?>
                        <section class="profile-modal-reasons" aria-labelledby="<?= e($modalId) ?>-reasons-heading">
                            <h3 id="<?= e($modalId) ?>-reasons-heading">Why you may connect</h3>
                            <ul>
                                <?php foreach (array_values(array_unique($reasons)) as $reason): ?>
                                    <li><?= e($reason) ?></li>
                                <?php endforeach; ?>
                            </ul>
                        </section>
                    <?php endif; ?>
                </div>
            </dialog>
        </article>
    <?php endforeach; ?>
</div>
