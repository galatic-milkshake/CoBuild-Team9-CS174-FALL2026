<?php
declare(strict_types=1);

// Keeps the code and the database in step.
//
// Each file in database/migrations/ records itself in the schema_migrations
// table when it runs. REQUIRED_MIGRATIONS lists the migrations this version of
// the code needs. If the database is missing any of them, every page shows a
// "being updated" message (HTTP 503) instead of failing with SQL errors.
//
// When you add a migration, add its name here in the same pull request.
// See database/migrations/README.md.
const REQUIRED_MIGRATIONS = [
    '000_create_schema_migrations',
];

/**
 * Returns the required migrations that the database has not run yet.
 */
function missing_migrations(PDO $pdo): array
{
    try {
        $applied = $pdo->query('SELECT version FROM schema_migrations')->fetchAll(PDO::FETCH_COLUMN);
    } catch (PDOException $exception) {
        // 42S02 = table not found: not even the first migration has run.
        if ($exception->getCode() === '42S02') {
            return REQUIRED_MIGRATIONS;
        }

        throw $exception;
    }

    return array_values(array_diff(REQUIRED_MIGRATIONS, $applied));
}

/**
 * Stops the request with a clear "being updated" response.
 * Migration names are shown so a teammate can see which file to run;
 * they reveal nothing secret.
 */
function respond_migration_required(array $missing): void
{
    error_log('CoBuild database is missing migrations: ' . implode(', ', $missing));
    http_response_code(503);
    header('Retry-After: 300');
    header('Cache-Control: no-store');

    if (request_wants_json()) {
        respond_with_json(503, [
            'ok' => false,
            'message' => 'CoBuild is being updated. Please try again in a few minutes.',
        ]);
    }

    header('Content-Type: text/html; charset=UTF-8');
    ?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Updating | CoBuild</title>
    <style>
        body { font-family: system-ui, sans-serif; max-width: 34rem; margin: 15vh auto; padding: 0 1.5rem; color: #1f2430; line-height: 1.6; }
        h1 { font-size: 1.6rem; margin-bottom: 0.5rem; }
        .team { margin-top: 2rem; padding-top: 1rem; border-top: 1px solid #dde1e8; color: #5d6475; font-size: 0.9rem; }
        code { background: #f1f3f7; padding: 0.1rem 0.35rem; border-radius: 4px; }
    </style>
</head>
<body>
    <h1>CoBuild is being updated</h1>
    <p>Please try again in a few minutes.</p>
    <p class="team">
        For the CoBuild team: the database is missing
        <?php foreach ($missing as $index => $version): ?><?= $index > 0 ? ', ' : '' ?><code><?= e($version) ?>.sql</code><?php endforeach; ?>.
        Run it from <code>database/migrations/</code> as described in <code>docs/deployment.md</code>.
    </p>
</body>
</html>
<?php
    exit;
}
