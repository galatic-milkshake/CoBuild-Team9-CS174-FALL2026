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

// Keyword search (top of the page): works without an Interest card.
// The Filters panel (including campus or city) narrows it too.
$search = validate_discover_search($_GET);
$searchResults = $errors === [] ? discover_keyword_search($pdo, $userId, $search, $filters) : null;
$searchQuery = array_filter([
    'q' => $search['q'],
    'search_page' => $search['page'] > 1 ? $search['page'] : null,
], static fn ($value): bool => $value !== null && $value !== '');

if ($errors !== []) {
    http_response_code(422);
} else {
    // Saved people live in Saved profiles, so Discover leaves them out everywhere.
    $matches = search_discovery_profiles($pdo, $userId, $filters, true);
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

// Which tab is open: the one asked for, else Search after a search, else
// Categories when one is chosen, else For you.
$requestedTab = is_string($_GET['tab'] ?? null) ? $_GET['tab'] : '';
$activeTab = in_array($requestedTab, ['for-you', 'categories', 'search'], true) ? $requestedTab : '';
if ($activeTab === 'search' && $searchResults === null) {
    $activeTab = '';
}
if ($activeTab === '') {
    $activeTab = $searchResults !== null ? 'search' : ($selectedCategory !== null ? 'categories' : 'for-you');
}

$returnPage = 'discover';
$returnQuery = $filters + $categoryQuery + $searchQuery + ['tab' => $activeTab];
$pageTitle = 'Discover collaborators';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<div class="discover-heading-row">
    <h1>Discover collaborators</h1>
    <a href="<?= e(app_url('connections.php#saved-profiles')) ?>">View saved profiles</a>
</div>

<?php
$filtersOpen = $errors !== [];
// Keep everything else the same when a tab, filter or search reloads the page.
$tabQuery = static fn (string $tab): string => app_url('discover.php?' . http_build_query($filters + $categoryQuery + $searchQuery + ['tab' => $tab]));
?>
<section class="card discover-toolbar" id="discover-search" aria-label="Search and filter people">
    <form class="form discover-search-form" method="get" action="<?= e(app_url('discover.php')) ?>" role="search">
        <?php foreach ($filters as $filterKey => $filterValue): ?>
            <input type="hidden" name="<?= e($filterKey) ?>" value="<?= e((string) $filterValue) ?>">
        <?php endforeach; ?>
        <div class="discover-search-row">
            <label class="visually-hidden" for="discover-search-q">Search people by tag or project</label>
            <span class="discover-search-field">
                <svg aria-hidden="true" focusable="false" width="18" height="18" viewBox="0 0 24 24">
                    <circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/>
                    <path d="m20 20-3.5-3.5" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                </svg>
                <input id="discover-search-q" type="search" name="q" maxlength="<?= DISCOVER_SEARCH_MAX_LENGTH ?>"
                    value="<?= e($search['q']) ?>" placeholder="Search people by tag or project, e.g. fintech, game dev">
            </span>
            <button class="button" type="submit">Search</button>
            <button class="button button-filter" type="button" data-toolbar-toggle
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

    </form>

    <div class="discover-toolbar-panel" id="discovery-filter-panel" <?= $filtersOpen ? '' : 'hidden' ?>>
        <form class="form discovery-filter-form" method="get" action="<?= e(app_url('discover.php')) ?>">
            <?php foreach ($categoryQuery + $searchQuery + ['tab' => $activeTab] as $keepKey => $keepValue): ?>
                <input type="hidden" name="<?= e($keepKey) ?>" value="<?= e((string) $keepValue) ?>">
            <?php endforeach; ?>
            <p class="field-hint">Filters narrow everyone you see: For you, Categories and Search.</p>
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
                    <a href="<?= e(app_url('discover.php' . ($searchQuery === [] ? '' : '?' . http_build_query($searchQuery)))) ?>">Clear filters</a>
                </div>
        </form>
    </div>
    <?php // Without JavaScript the buttons cannot open the panels, so show them. ?>
    <noscript><style>.discover-toolbar-panel[hidden] { display: block; }</style></noscript>
</section>

<?php
$discoverTabs = ['for-you' => 'For you', 'categories' => 'Categories'];
$tabPanelIds = ['for-you' => 'discovery-results', 'categories' => 'discover-categories', 'search' => 'discover-tab-search'];
if ($searchResults !== null) {
    $discoverTabs['search'] = 'Search';
}
?>
<div class="discover-tabs" role="tablist" aria-label="Ways to find people" data-discover-tabs>
    <?php foreach ($discoverTabs as $tabKey => $tabLabel): ?>
        <?php $isActive = $activeTab === $tabKey; ?>
        <a class="discover-tab" role="tab" id="discover-tab-<?= e($tabKey) ?>-label" href="<?= e($tabQuery($tabKey)) ?>"
            data-tab="<?= e($tabKey) ?>" aria-controls="<?= e($tabPanelIds[$tabKey]) ?>"
            aria-selected="<?= $isActive ? 'true' : 'false' ?>" tabindex="<?= $isActive ? '0' : '-1' ?>">
            <?= e($tabLabel) ?>
            <?php if ($tabKey === 'search'): ?>
                <span class="discover-tab-count"><?= (int) $searchResults['total'] ?></span>
            <?php endif; ?>
        </a>
    <?php endforeach; ?>
</div>

<div id="discovery-content" data-remove-on-save>
    <section id="discovery-results" class="discover-tab-panel" role="tabpanel" tabindex="-1"
        aria-labelledby="discover-tab-for-you-label" data-tab-panel="for-you"
        <?= $activeTab === 'for-you' ? '' : 'hidden' ?>>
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
            <p class="discover-tab-hint">People who share tags with your interests come first.</p>
            <?php foreach ($sections as $sectionIndex => $section): ?>
                <?php
                $sectionHeadingId = 'discovery-interest-' . $sectionIndex;
                $cards = $section['cards'];
                $cardIdSuffix = 'interest-' . $sectionIndex;
                $savedForLabel = $section['interest'];
                ?>
                <div class="discovery-interest-shell" id="interest-section-<?= $sectionIndex ?>">
                    <details class="discovery-interest-section discovery-interest-accent" data-interest-section="<?= $sectionIndex ?>"
                        style="--folder-color: <?= interest_accent_colour($sectionIndex) ?>"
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
                                $nextQuery = $filters + $categoryQuery + $searchQuery + ['tab' => 'for-you', 'more' => $nextMorePages];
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
        <section id="discover-categories" class="discover-tab-panel discover-categories" role="tabpanel"
            aria-labelledby="discover-tab-categories-label" data-tab-panel="categories"
            <?= $activeTab === 'categories' ? '' : 'hidden' ?>>
            <p class="discover-tab-hint">Browse people by the kind of interests they have, even outside your own Interest Map.</p>

            <ul class="discover-category-grid">
                <?php foreach (INTEREST_CATEGORIES as $categoryKey => $category): ?>
                    <?php
                    $isSelected = $selectedCategory === $categoryKey;
                    $categoryCount = $categoryBrowse['counts'][$categoryKey] ?? 0;
                    $categoryLinkQuery = $filters + $searchQuery + ['tab' => 'categories'] + ($isSelected ? [] : ['category' => $categoryKey]);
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
                                href="<?= e(app_url('discover.php?' . http_build_query($filters + $searchQuery + ['tab' => 'categories'])) . '#discover-categories') ?>"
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
                                $savedForLabel = null;
                                require __DIR__ . '/../app/views/partials/discovery_cards.php';
                                ?>
                            <?php endif; ?>

                            <?php if ($categorySection['has_more']): ?>
                                <?php
                                $nextCategoryQuery = $filters + $searchQuery + ['tab' => 'categories'] + [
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

    <?php if ($searchResults !== null): ?>
        <section id="discover-tab-search" class="discover-tab-panel" role="tabpanel" aria-labelledby="discover-tab-search-label"
            data-tab-panel="search" <?= $activeTab === 'search' ? '' : 'hidden' ?>>
        <details class="discovery-interest-section discover-search-results" open
            aria-labelledby="discover-search-results-heading">
            <summary class="discovery-interest-summary">
                <span class="discovery-interest-summary-content">
                    <span class="discovery-interest-kicker">Search results</span>
                    <span class="discovery-interest-title" id="discover-search-results-heading">
                        <?= (int) $searchResults['total'] ?> <?= $searchResults['total'] === 1 ? 'person' : 'people' ?>
                        <?php if ($search['q'] !== ''): ?>for “<?= e($search['q']) ?>”<?php endif; ?>
                        <?php if (($filters['location'] ?? '') !== ''): ?>in <?= e($filters['location']) ?><?php endif; ?>
                    </span>
                </span>
            </summary>

            <div class="discovery-interest-content">
                <?php if ($searchResults['cards'] === []): ?>
                    <p class="muted discover-search-empty">No one matches yet. Try a shorter or different keyword, or loosen your filters.</p>
                <?php else: ?>
                    <?php
                    $cards = $searchResults['cards'];
                    $cardIdSuffix = 'search';
                    $savedForLabel = null;
                    require __DIR__ . '/../app/views/partials/discovery_cards.php';
                    ?>
                <?php endif; ?>

                <div class="discover-search-results-actions">
                    <?php if ($searchResults['has_more']): ?>
                        <a class="button button-secondary"
                            href="<?= e(app_url('discover.php?' . http_build_query(['search_page' => $searchResults['page'] + 1] + $searchQuery)) . '#discover-tab-search') ?>">
                            Show more results
                        </a>
                    <?php endif; ?>
                    <a class="discover-search-clear" href="<?= e(app_url('discover.php' . (($filters + $categoryQuery) === [] ? '' : '?' . http_build_query($filters + $categoryQuery)))) ?>">Clear search</a>
                </div>
            </div>
        </details>
        </section>
    <?php endif; ?>
</div>

<?php if (saved_profile_groups_available($pdo)): ?>
    <?php $saveGroupChoices = saved_group_choices($pdo, $userId); ?>
    <!-- Opened by app.js when Save is pressed: which projects is this person saved for? -->
    <dialog class="save-groups-dialog" id="save-groups-dialog" aria-labelledby="save-groups-heading">
        <form class="form save-groups-form" method="dialog" data-save-groups-form novalidate>
            <h2 id="save-groups-heading">Save <span data-save-groups-name>this person</span> for which project?</h2>
            <p class="muted">Tick one or more. You’ll find them under each one in Saved profiles.</p>

            <fieldset class="save-groups-list" data-save-groups-list>
                <legend class="visually-hidden">Your projects and groups</legend>
                <?php foreach ($saveGroupChoices as $choiceIndex => $choice): ?>
                    <label class="save-groups-option">
                        <input type="checkbox" value="<?= e($choice) ?>" data-save-group>
                        <span><?= e($choice) ?></span>
                    </label>
                <?php endforeach; ?>
            </fieldset>

            <button class="button button-quiet save-groups-add-toggle" type="button"
                data-save-groups-toggle aria-expanded="false" aria-controls="save-groups-new">
                <span aria-hidden="true">+</span> Add new group
            </button>
            <div class="save-groups-new" id="save-groups-new" data-save-groups-new hidden>
                <label for="save-groups-new-input">New group name</label>
                <div class="save-groups-new-row">
                    <input id="save-groups-new-input" type="text" maxlength="<?= SAVED_GROUP_MAX_LENGTH ?>"
                        placeholder="e.g. Hackathon teammates" data-save-groups-input>
                    <button class="button button-secondary" type="button" data-save-groups-add>Add</button>
                </div>
            </div>

            <p class="save-groups-error" data-save-groups-error role="alert" hidden></p>

            <div class="form-actions save-groups-actions">
                <button class="button button-secondary" type="button" data-save-groups-cancel>Cancel</button>
                <button class="button" type="submit">Save</button>
            </div>
        </form>
    </dialog>
<?php endif; ?>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
