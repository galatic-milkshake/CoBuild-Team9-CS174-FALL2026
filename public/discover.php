<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/discovery_repository.php';
require_once __DIR__ . '/../app/services/discovery_service.php';

$userId = require_discovery_viewer($pdo);
require_completed_profile($pdo, $userId);
$options = discovery_filter_options($pdo);
$morePages = validate_discovery_more($_GET);
[$filters, , $errors] = validate_discovery_filters($_GET, $options);
$sections = [];

if ($errors !== []) {
    http_response_code(422);
} else {
    $matches = search_discovery_profiles($pdo, $userId, $filters);
    $sections = personalized_discovery_sections($pdo, $userId, $matches, $morePages);
}

$returnPage = 'discover';
$returnQuery = $filters;
$pageTitle = 'Discover collaborators';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<h1>Discover collaborators</h1>
<p><a href="<?= e(app_url('saved.php')) ?>">View saved profiles</a></p>

<div id="discovery-content">
    <details class="discovery-filter-card" <?= $filters !== [] || $errors !== [] ? 'open' : '' ?>>
        <summary class="discovery-filter-summary">
            <span>
                <span class="discovery-filter-kicker">Refine results</span>
                <span class="discovery-filter-title">Filters</span>
            </span>
        </summary>
        <form id="discovery-filters" class="form discovery-filter-form" method="get"
            action="<?= e(app_url('discover.php')) ?>">
            <div class="field-row">
                <?php foreach ($options as $key => [$label, $choices]): ?>
                    <div class="field">
                        <label for="filter-<?= e($key) ?>"><?= e($label) ?></label>
                        <select id="filter-<?= e($key) ?>" name="<?= e($key) ?>">
                            <option value="">Any</option>
                            <?php foreach ($choices as $value => $name): ?>
                                <option value="<?= e($value) ?>" <?= ($filters[$key] ?? null) === $value ? 'selected' : '' ?>>
                                    <?= e($name) ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                <?php endforeach; ?>
                <div class="field">
                    <label for="filter-location">Campus or city</label>
                    <input id="filter-location" type="text" name="location" maxlength="100"
                        value="<?= e($filters['location'] ?? '') ?>">
                </div>
            </div>
            <div class="form-actions">
                <button class="button" type="submit">Apply filters</button>
                <a href="<?= e(app_url('discover.php')) ?>">Clear filters</a>
            </div>
        </form>
    </details>

    <section id="discovery-results" aria-labelledby="discovery-results-heading" tabindex="-1">
        <h2 id="discovery-results-heading">Results</h2>
        <?php if ($errors !== []): ?>
            <ul role="alert">
                <?php foreach ($errors as $error): ?>
                    <li><?= e($error) ?></li>
                <?php endforeach; ?>
            </ul>
        <?php elseif ($sections === []): ?>
            <p>Set up your Interest Map to get personalized collaborator sections.</p>
            <p><a class="button" href="<?= e(app_url('interest-map.php')) ?>">Build your Interest Map</a></p>
        <?php else: ?>
            <p>Matches are ranked by shared tags, related interests, work mode, then location.</p>
            <?php foreach ($sections as $sectionIndex => $section): ?>
                <?php
                $sectionHeadingId = 'discovery-interest-' . $sectionIndex;
                $cards = $section['cards'];
                $cardIdSuffix = 'interest-' . $sectionIndex;
                ?>
                <div class="discovery-interest-shell">
                    <details class="discovery-interest-section" data-interest-section="<?= $sectionIndex ?>"
                        <?= $section['page'] > 1 ? 'open' : '' ?> aria-labelledby="<?= e($sectionHeadingId) ?>">
                        <summary class="discovery-interest-summary">
                            <span class="discovery-interest-summary-content">
                                <span class="discovery-interest-kicker">Interest</span>
                                <span class="discovery-interest-title" id="<?= e($sectionHeadingId) ?>">
                                    <?= e($section['interest']) ?>
                                </span>
                                <?php if ($section['tags'] !== []): ?>
                                    <span class="tag-list" aria-label="Your tags for this interest">
                                        <?php foreach ($section['tags'] as $tag): ?>
                                            <span class="tag"><?= e($tag) ?></span>
                                        <?php endforeach; ?>
                                    </span>
                                <?php endif; ?>
                            </span>
                        </summary>

                        <div class="discovery-interest-content">
                            <?php if ($cards === []): ?>
                                <p class="muted">No related people found for this interest yet.</p>
                            <?php else: ?>
                                <?php require __DIR__ . '/../app/views/partials/discovery_cards.php'; ?>
                            <?php endif; ?>

                            <?php if ($section['has_more']): ?>
                                <?php
                                $nextMorePages = $morePages;
                                $nextMorePages[$sectionIndex] = $section['page'] + 1;
                                $nextQuery = $filters + ['more' => $nextMorePages];
                                ?>
                                <p class="discovery-more-actions">
                                    <a class="button button-secondary" data-find-more
                                        href="<?= e(app_url('discover.php?' . http_build_query($nextQuery))) ?>">
                                        Find more for <?= e($section['interest']) ?>
                                    </a>
                                </p>
                            <?php endif; ?>
                        </div>
                    </details>
                </div>
            <?php endforeach; ?>
        <?php endif; ?>
    </section>
</div>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
