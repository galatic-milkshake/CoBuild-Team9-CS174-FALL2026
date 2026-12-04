<?php
declare(strict_types=1);

require_once __DIR__ . '/direct_access_guard.php';

// Provides shared server-side input validation.
function validate_required_string($value, string $fieldName, int $maxLength = 255): array
{
    $errors = [];

    if (!is_string($value) || trim($value) === '') {
        $errors[] = "{$fieldName} is required.";
        return $errors;
    }

    $length = function_exists('mb_strlen')
        ? mb_strlen(trim($value))
        : strlen(trim($value));

    if ($length > $maxLength) {
        $errors[] = "{$fieldName} must be {$maxLength} characters or fewer.";
    }

    return $errors;
}

function validate_email_address($value, string $fieldName = 'Email'): array
{
    if (!is_string($value) || filter_var(trim($value), FILTER_VALIDATE_EMAIL) === false) {
        return ["{$fieldName} must be a valid email address."];
    }

    return [];
}

function validate_password($value, int $minimumLength = 8, int $maximumBytes = 72): array
{
    if (!is_string($value)) {
        return ['Password is required.'];
    }

    if (strpos($value, "\0") !== false) {
        return ['Password contains an invalid character.'];
    }

    $length = strlen($value);

    if ($length < $minimumLength) {
        return ["Password must be at least {$minimumLength} characters long."];
    }

    if ($length > $maximumBytes) {
        return ["Password must be {$maximumBytes} bytes or fewer."];
    }

    return [];
}

/**
 * Options for every password_hash() call. A fixed bcrypt cost keeps all hashes
 * equally slow on any PHP version, which the login timing protection relies on.
 */
const PASSWORD_HASH_OPTIONS = ['cost' => 12];
