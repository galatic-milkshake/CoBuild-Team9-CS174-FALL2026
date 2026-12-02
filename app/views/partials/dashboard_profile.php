<?php
declare(strict_types=1);

// Dashboard section for the profile module (owner: Lin).
// Requires $pdo and $userId, plus profile_repository.php and profile_service.php.
$dashboardProfile = find_profile($pdo, $userId);
?>
<section class="card" aria-labelledby="dashboard-profile-heading">
    <h2 id="dashboard-profile-heading">Your profile</h2>

    <?php if ($dashboardProfile === null): ?>
        <p>You have not created your profile yet. Other students cannot find you until you do.</p>
        <a class="button" href="<?= e(app_url('edit-profile.php')) ?>">Create your profile</a>
    <?php else: ?>
        <?php
        $dashboardSkills = find_profile_skills($pdo, $userId);
        $dashboardInterestCount = count(find_profile_interests($pdo, $userId));
        ?>
        <div class="identity">
            <?= profile_avatar($dashboardProfile['photo_filename'], $dashboardProfile['display_name'], 'md') ?>
            <p>
                <strong><?= e($dashboardProfile['display_name']) ?></strong>
                <?php if ($dashboardProfile['headline'] !== null): ?>
                    <br><span class="muted"><?= e($dashboardProfile['headline']) ?></span>
                <?php endif; ?>
            </p>
        </div>
        <ul class="tag-list">
            <li class="tag"><?= count($dashboardSkills['offered']) ?> skills offered</li>
            <li class="tag"><?= count($dashboardSkills['wanted']) ?> skills wanted</li>
            <li class="tag"><?= $dashboardInterestCount ?> interests</li>
            <li class="tag">
                Contact visible to:
                <?= e(profile_option_label(PROFILE_CONTACT_VISIBILITIES, $dashboardProfile['contact_visibility'])) ?>
            </li>
        </ul>
        <p>
            <a class="button" href="<?= e(app_url('profile.php')) ?>">View profile</a>
            <a class="button button-secondary" href="<?= e(app_url('edit-profile.php')) ?>">Edit profile</a>
        </p>
    <?php endif; ?>
</section>
