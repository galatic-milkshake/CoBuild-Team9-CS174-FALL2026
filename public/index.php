<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

$pageTitle = 'Build better together';
require __DIR__ . '/../app/views/partials/header.php';
?>
<section class="hero" aria-labelledby="hero-heading">
    <div class="hero-copy">
        <p class="eyebrow">Student collaboration, made easier</p>
        <h1 id="hero-heading">Find the right people to build with.</h1>
        <p class="hero-lead">
            CoBuild helps students discover teammates with complementary skills,
            shared interests and aligned goals.
        </p>
        <div class="hero-actions">
            <a class="button" href="<?= e(app_url('register.php')) ?>">Create an account</a>
            <a class="button button-secondary" href="<?= e(app_url('login.php')) ?>">Log in</a>
        </div>
    </div>

    <div class="hero-panel card">
        <p class="eyebrow">Start with your profile</p>
        <h2>Make your next collaboration more intentional.</h2>
        <ul class="feature-list">
            <li>Share the skills you can offer.</li>
            <li>Describe what you want to learn or build.</li>
            <li>Connect with students who fit your goals.</li>
        </ul>
    </div>
</section>

<section class="feature-grid" aria-label="How CoBuild works">
    <article class="card">
        <h2>Show your strengths</h2>
        <p class="muted">Create a profile that makes your experience, interests and working style easy to understand.</p>
    </article>
    <article class="card">
        <h2>Discover a better fit</h2>
        <p class="muted">Find people based on the skills they offer and the collaboration they are looking for.</p>
    </article>
    <article class="card">
        <h2>Build with confidence</h2>
        <p class="muted">Start conversations with teammates who share your direction and expectations.</p>
    </article>
</section>

<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>
