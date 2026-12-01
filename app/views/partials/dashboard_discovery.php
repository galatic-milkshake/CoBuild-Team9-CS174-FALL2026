<?php
declare(strict_types=1);
?>
<section class="card" aria-labelledby="dashboard-discovery-heading">
    <h2 id="dashboard-discovery-heading">Find collaborators</h2>
    <p>Explore people with complementary skills and revisit profiles you’ve saved.</p>
    <div class="form-actions">
        <a class="button" href="<?= e(app_url('discover.php')) ?>">Discover collaborators</a>
        <a class="button button-secondary" href="<?= e(app_url('saved.php')) ?>">Saved profiles</a>
    </div>
</section>
