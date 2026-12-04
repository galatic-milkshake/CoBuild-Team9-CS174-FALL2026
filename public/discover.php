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
[$selectedCategory, $categoryPage] = validate_discovery_category($_GET);
// ?open=N expands interest section N, e.g. from "Discover people" on a profile card.
$openValue = $_GET['open'] ?? null;
$openSection = is_string($openValue) && ctype_digit($openValue) ? (int) $openValue : null;
$sections = [];
$categoryBrowse = null;

if ($errors !== []) {
    http_response_code(422);
} else {
    $matches = search_discovery_profiles($pdo, $userId, $filters);
    $sections = personalized_discovery_sections($pdo, $userId, $matches, $morePages);
    $categoryBrowse = discovery_category_browse($pdo, $userId, $matches, $selectedCategory, $categoryPage);
}

// When an interest has no matches, suggest tags other students already use.
$popularSuggestions = null;
if ($errors === [] && ($sections === [] || in_array([], array_column($sections, 'cards'), true))) {
    $popularSuggestions = discovery_popular_suggestions($pdo, $userId, 8);
}
$renderMatchTip = static function (array $suggestions, string $editHref): void {
    if ($suggestions['tags'] === []) {
        return;
    }
    ?>
    <div class="suggestion-tip discovery-match-tip">
        <p><strong>Tip:</strong> you match people who share a tag. These tags already have matches:</p>
        <p class="suggestion-row">
            <?php foreach ($suggestions['tags'] as $suggestion): ?>
                <span class="suggestion-chip suggestion-chip-static">
                    <?= e($suggestion['label']) ?>
                    <span class="suggestion-count"><?= (int) $suggestion['count'] ?></span>
                </span>
            <?php endforeach; ?>
        </p>
        <a class="button button-secondary" href="<?= e($editHref) ?>">Add one of these tags</a>
    </div>
    <?php
};

// Keep the chosen category when filters, "Find more" or Save reload the page.
$categoryQuery = $selectedCategory === null
    ? []
    : ['category' => $selectedCategory] + ($categoryPage > 1 ? ['category_page' => $categoryPage] : []);

$returnPage = 'discover';
$returnQuery = $filters + $categoryQuery;
$pageTitle = 'Discover collaborators';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<h1>Discover collaborators</h1>
<p><a href="<?= e(app_url('connections.php#saved-profiles')) ?>">View saved profiles</a></p>

<div id="discovery-content">
    <section id="discovery-results" aria-labelledby="discovery-results-heading" tabindex="-1">
        <?php $filtersOpen = $filters !== [] || $errors !== []; ?>
        <div class="discovery-results-header">
            <h2 id="discovery-results-heading">Results</h2>
            <button class="button button-filter" type="button" data-filter-toggle
                aria-controls="discovery-filter-panel" aria-expanded="<?= $filtersOpen ? 'true' : 'false' ?>">
                <svg aria-hidden="true" focusable="false" width="16" height="16" viewBox="0 0 24 24">
                    <path fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" d="M3 5h18l-7 8v6l-4 2v-8z"/>
                </svg>
                Filters
                <?php if ($filters !== []): ?>
                    <span class="filter-count" aria-label="<?= e(count($filters) . ' active') ?>"><?= count($filters) ?></span>
                <?php endif; ?>
            </button>
        </div>

        <div id="discovery-filter-panel" class="discovery-filter-panel" <?= $filtersOpen ? '' : 'hidden' ?>>
            <form id="discovery-filters" class="form discovery-filter-form" method="get"
                action="<?= e(app_url('discover.php')) ?>">
                <?php if ($selectedCategory !== null): ?>
                    <input type="hidden" name="category" value="<?= e($selectedCategory) ?>">
                <?php endif; ?>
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
        </div>
        <?php // Without JavaScript the Filters button cannot open the panel, so show it. ?>
        <noscript><style>#discovery-filter-panel[hidden] { display: block; }</style></noscript>

        <?php if ($errors !== []): ?>
            <ul role="alert">
                <?php foreach ($errors as $error): ?>
                    <li><?= e($error) ?></li>
                <?php endforeach; ?>
            </ul>
        <?php elseif ($sections === []): ?>
            <p>Set up your Interest Map to get personalized collaborator sections.</p>
            <p><a class="button" href="<?= e(app_url('interest-map.php')) ?>">Build your Interest Map</a></p>
            <?php if ($popularSuggestions !== null) {
                $renderMatchTip($popularSuggestions, app_url('interest-map.php'));
            } ?>
        <?php else: ?>
            <p>Matches are ranked by shared tags, related interests, work mode, then location.</p>
            <?php foreach ($sections as $sectionIndex => $section): ?>
                <?php
                $sectionHeadingId = 'discovery-interest-' . $sectionIndex;
                $cards = $section['cards'];
                $cardIdSuffix = 'interest-' . $sectionIndex;
                ?>
                <div class="discovery-interest-shell" id="interest-section-<?= $sectionIndex ?>">
                    <details class="discovery-interest-section" data-interest-section="<?= $sectionIndex ?>"
                        <?= $section['page'] > 1 || $openSection === $sectionIndex ? 'open' : '' ?> aria-labelledby="<?= e($sectionHeadingId) ?>">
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
                                <?php if ($popularSuggestions !== null) {
                                    $renderMatchTip($popularSuggestions, app_url('interest-map.php?card=' . $sectionIndex));
                                } ?>
                            <?php else: ?>
                                <?php require __DIR__ . '/../app/views/partials/discovery_cards.php'; ?>
                            <?php endif; ?>

                            <?php if ($section['has_more']): ?>
                                <?php
                                $nextMorePages = $morePages;
                                $nextMorePages[$sectionIndex] = $section['page'] + 1;
                                $nextQuery = $filters + $categoryQuery + ['more' => $nextMorePages];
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

    <?php if ($categoryBrowse !== null): ?>
        <section id="discover-categories" class="discover-categories" aria-labelledby="discover-categories-heading">
            <div class="discover-categories-header">
                <h2 id="discover-categories-heading">Discover new interests</h2>
                <p class="muted">Browse people by the kind of interests they have, even outside your own Interest Map.</p>
            </div>

            <ul class="discover-category-grid">
                <?php foreach (INTEREST_CATEGORIES as $categoryKey => $category): ?>
                    <?php
                    $isSelected = $selectedCategory === $categoryKey;
                    $categoryCount = $categoryBrowse['counts'][$categoryKey] ?? 0;
                    $categoryLinkQuery = $isSelected ? $filters : $filters + ['category' => $categoryKey];
                    // Opening a category jumps to its people; closing it returns to the grid.
                    $categoryHref = app_url('discover.php' . ($categoryLinkQuery === [] ? '' : '?' . http_build_query($categoryLinkQuery)))
                        . ($isSelected ? '#discover-categories' : '#discover-category-results');
                    ?>
                    <li>
                        <a class="discover-category-tile discover-category-<?= e($categoryKey) ?>" data-category-link
                            href="<?= e($categoryHref) ?>"
                            <?= $isSelected ? 'aria-current="true"' : '' ?>>
                            <span class="discover-category-name"><?= e($category['label']) ?></span>
                            <span class="discover-category-examples"><?= e($category['examples']) ?></span>
                            <span class="discover-category-count">
                                <?= $categoryCount ?> <?= $categoryCount === 1 ? 'person' : 'people' ?>
                            </span>
                        </a>
                    </li>
                <?php endforeach; ?>
            </ul>

            <?php $categorySection = $categoryBrowse['selected']; ?>
            <?php if ($categorySection !== null): ?>
                <div class="discovery-interest-shell" id="discover-category-results">
                    <div class="discovery-interest-section discovery-category-results"
                        aria-labelledby="discover-category-results-heading">
                        <div class="discovery-category-results-header">
                            <span class="discovery-interest-kicker">Category</span>
                            <h3 class="discovery-interest-title" id="discover-category-results-heading">
                                <?= e($categorySection['label']) ?>
                            </h3>
                            <a class="discovery-category-close" data-category-link
                                href="<?= e(app_url('discover.php' . ($filters === [] ? '' : '?' . http_build_query($filters))) . '#discover-categories') ?>"
                                aria-label="<?= e('Close ' . $categorySection['label']) ?>" title="Close category">
                                <span aria-hidden="true">&times;</span>
                            </a>
                        </div>

                        <div class="discovery-interest-content">
                            <?php if ($categorySection['cards'] === []): ?>
                                <p class="muted">No one has interests in this category yet.</p>
                            <?php else: ?>
                                <?php
                                $cards = $categorySection['cards'];
                                $cardIdSuffix = 'category-' . $categorySection['key'];
                                require __DIR__ . '/../app/views/partials/discovery_cards.php';
                                ?>
                            <?php endif; ?>

                            <?php if ($categorySection['has_more']): ?>
                                <?php
                                $nextCategoryQuery = $filters + [
                                    'category' => $categorySection['key'],
                                    'category_page' => $categorySection['page'] + 1,
                                ];
                                ?>
                                <p class="discovery-more-actions">
                                    <a class="button button-secondary" data-category-link
                                        href="<?= e(app_url('discover.php?' . http_build_query($nextCategoryQuery)) . '#discover-category-results') ?>">
                                        Find more in <?= e($categorySection['label']) ?>
                                    </a>
                                </p>
                            <?php endif; ?>
                        </div>
                    </div>
                </div>
            <?php endif; ?>
        </section>
    <?php endif; ?>
</div>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
