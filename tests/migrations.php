<?php
declare(strict_types=1);

// Checks that migrations, schema.sql and REQUIRED_MIGRATIONS agree.
// Run before opening a pull request that touches the database:
//   php tests/migrations.php

require_once __DIR__ . '/../app/core/migrations.php';

$root = dirname(__DIR__);
$failures = [];
$files = glob($root . '/database/migrations/*.sql') ?: [];
$names = [];
$numbers = [];

foreach ($files as $file) {
    $name = basename($file, '.sql');
    $names[] = $name;

    if (preg_match('/\A(\d{3})_[a-z0-9_]+\z/', $name, $match) !== 1) {
        $failures[] = "{$name}.sql: name must look like 001_short_description.sql";
        continue;
    }

    if (isset($numbers[$match[1]])) {
        $failures[] = "{$name}.sql: number {$match[1]} is already used by {$numbers[$match[1]]}.sql";
    }
    $numbers[$match[1]] = $name;

    // The last statement must record this migration, so it is only marked
    // as applied after everything above it has succeeded.
    $sql = trim((string) preg_replace('/^\s*--.*$/m', '', (string) file_get_contents($file)));
    $statements = array_values(array_filter(array_map('trim', explode(';', $sql))));
    $last = end($statements) ?: '';
    $expected = "INSERT INTO schema_migrations (version) VALUES ('{$name}')";

    if (preg_replace('/\s+/', ' ', $last) !== $expected) {
        $failures[] = "{$name}.sql: must end with: {$expected};";
    }
}

$schema = (string) file_get_contents($root . '/database/schema.sql');

foreach ($names as $name) {
    if (!str_contains($schema, "('{$name}')")) {
        $failures[] = "schema.sql: add ('{$name}') to the schema_migrations list, and make schema.sql include that change";
    }

    if (!in_array($name, REQUIRED_MIGRATIONS, true)) {
        $failures[] = "app/core/migrations.php: add '{$name}' to REQUIRED_MIGRATIONS";
    }
}

foreach (REQUIRED_MIGRATIONS as $required) {
    if (!in_array($required, $names, true)) {
        $failures[] = "REQUIRED_MIGRATIONS lists '{$required}', but database/migrations/{$required}.sql does not exist";
    }
}

if ($failures !== []) {
    fwrite(STDERR, "Migration checks failed:\n - " . implode("\n - ", $failures) . "\n");
    exit(1);
}

printf("Migration checks passed (%d migration%s).\n", count($names), count($names) === 1 ? '' : 's');
