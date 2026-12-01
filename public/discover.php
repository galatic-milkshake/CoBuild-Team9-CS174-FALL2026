<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/discovery_repository.php';
require_once __DIR__ . '/../app/services/discovery_service.php';

$userId = require_discovery_viewer($pdo);
$options = discovery_filter_options($pdo);
[$filters, $page, $errors] = validate_discovery_filters($_GET, $options);
$cards = [];
$hasNext = false;

if ($errors !== []) {
    http_response_code(422);
} else {
    $matches = search_discovery_profiles($pdo, $userId, $filters, $page);
    $hasNext = count($matches) > DISCOVERY_PAGE_SIZE;
    $cards = discovery_card_data($pdo, $userId, array_slice($matches, 0, DISCOVERY_PAGE_SIZE));
}

$returnPage = 'discover';
$returnQuery = $page === 1 ? $filters : $filters + ['page' => $page];
$pageTitle = 'Discover collaborators';
$pageScripts = ['assets/js/discovery.js'];
require __DIR__ . '/../app/views/partials/header.php';
?>
<h1>Discover collaborators</h1>
<p><a href="<?= e(app_url('saved.php')) ?>">View saved profiles</a></p>

<div id="discovery-content">
    <form id="discovery-filters" class="card form" method="get" action="<?= e(app_url('discover.php')) ?>">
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

    <section id="discovery-results" aria-labelledby="discovery-results-heading" tabindex="-1">
        <h2 id="discovery-results-heading">Results</h2>
        <?php if ($errors !== []): ?>
            <ul role="alert">
                <?php foreach ($errors as $error): ?>
                    <li><?= e($error) ?></li>
                <?php endforeach; ?>
            </ul>
        <?php elseif ($cards === []): ?>
            <p>No profiles match this search. Try adjusting the filters or returning to an earlier results page.</p>
        <?php else: ?>
            <p>Showing <?= count($cards) ?> <?= count($cards) === 1 ? 'profile' : 'profiles' ?> on page <?= $page ?>.</p>
            <?php require __DIR__ . '/../app/views/partials/discovery_cards.php'; ?>
        <?php endif; ?>

        <?php if ($errors === [] && ($page > 1 || $hasNext)): ?>
            <nav class="form-actions" aria-label="Results pages">
                <?php if ($page > 1): ?>
                    <a class="button button-secondary" href="<?= e(app_url('discover.php?' .
                        http_build_query($filters + ['page' => $page - 1]))) ?>">Previous page</a>
                <?php endif; ?>
                <?php if ($hasNext): ?>
                    <a class="button button-secondary" href="<?= e(app_url('discover.php?' .
                        http_build_query($filters + ['page' => $page + 1]))) ?>">Next page</a>
                <?php endif; ?>
            </nav>
        <?php endif; ?>
    </section>
</div>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
