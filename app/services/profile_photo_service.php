<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Stores profile photos and renders avatars.
//
// Uploads are never served as sent. Each one is checked, decoded with GD,
// cropped to a centred square, scaled to PROFILE_PHOTO_SIZE and re-saved as a
// new JPEG under a random name. Re-encoding drops metadata such as GPS
// location and anything that is not pixel data, so the stored file can only
// ever be an image. Only paths in the expected shape are deleted or shown.

const PROFILE_PHOTO_MAX_BYTES = 2 * 1024 * 1024;
const PROFILE_PHOTO_MAX_DIMENSION = 6000;
const PROFILE_PHOTO_SIZE = 400;
const PROFILE_PHOTO_DIRECTORY = 'uploads/avatars';
const PROFILE_PHOTO_TYPES = [
    'image/jpeg' => IMAGETYPE_JPEG,
    'image/png' => IMAGETYPE_PNG,
    'image/webp' => IMAGETYPE_WEBP,
];

/** Colours for initials avatars; each keeps white text at 4.5:1 or better. */
const PROFILE_AVATAR_COLOURS = ['#5a4fcf', '#b5472b', '#1d7a4b', '#0f6e7a', '#7a6203', '#a3366b'];

function profile_photo_public_root(): string
{
    return dirname(__DIR__, 2) . '/public';
}

function is_profile_photo_path(?string $path): bool
{
    return is_string($path)
        && preg_match('#\A' . preg_quote(PROFILE_PHOTO_DIRECTORY, '#') . '/[a-f0-9]{32}\.jpg\z#', $path) === 1;
}

/**
 * Was a file chosen in the photo field? (An empty file input still sends an entry.)
 */
function profile_photo_was_submitted($file): bool
{
    return is_array($file) && ($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_NO_FILE;
}

/**
 * Validate an uploaded photo, save a clean 400x400 JPEG copy and return its
 * path relative to public/.
 *
 * @param array<string, mixed> $file One entry from $_FILES.
 * @param bool $requireUploadedFile Only tests pass false, to use a local file.
 * @throws DomainException With a message that is safe to show the user.
 */
function store_profile_photo(array $file, ?string $publicRoot = null, bool $requireUploadedFile = true): string
{
    $error = (int) ($file['error'] ?? UPLOAD_ERR_NO_FILE);
    if (in_array($error, [UPLOAD_ERR_INI_SIZE, UPLOAD_ERR_FORM_SIZE], true)) {
        throw new DomainException('Your photo must be 2 MB or smaller.');
    }
    if ($error !== UPLOAD_ERR_OK) {
        throw new DomainException('Your photo could not be uploaded. Please try again.');
    }

    $temporaryPath = (string) ($file['tmp_name'] ?? '');
    if ($temporaryPath === '' || !is_file($temporaryPath)
        || ($requireUploadedFile && !is_uploaded_file($temporaryPath))) {
        throw new DomainException('Your photo could not be uploaded. Please try again.');
    }

    $size = filesize($temporaryPath);
    if ($size === false || $size === 0 || $size > PROFILE_PHOTO_MAX_BYTES) {
        throw new DomainException('Your photo must be 2 MB or smaller.');
    }

    // Trust the file's contents, never its name or the browser's claimed type.
    $mimeType = (new finfo(FILEINFO_MIME_TYPE))->file($temporaryPath);
    $imageInfo = @getimagesize($temporaryPath);
    if (
        !is_string($mimeType)
        || !isset(PROFILE_PHOTO_TYPES[$mimeType])
        || $imageInfo === false
        || $imageInfo[2] !== PROFILE_PHOTO_TYPES[$mimeType]
    ) {
        throw new DomainException('Please choose a JPG, PNG or WebP image.');
    }

    [$width, $height] = $imageInfo;
    if ($width < 1 || $height < 1 || $width > PROFILE_PHOTO_MAX_DIMENSION || $height > PROFILE_PHOTO_MAX_DIMENSION) {
        throw new DomainException('Please choose an image no larger than 6000 × 6000 pixels.');
    }

    $source = match ($mimeType) {
        'image/jpeg' => @imagecreatefromjpeg($temporaryPath),
        'image/png' => @imagecreatefrompng($temporaryPath),
        'image/webp' => @imagecreatefromwebp($temporaryPath),
    };
    if ($source === false) {
        throw new DomainException('That image could not be read. Please try another one.');
    }

    // Centre-crop to a square, then scale onto a white canvas (PNG transparency becomes white).
    $side = min($width, $height);
    $target = imagecreatetruecolor(PROFILE_PHOTO_SIZE, PROFILE_PHOTO_SIZE);
    imagefill($target, 0, 0, imagecolorallocate($target, 255, 255, 255));
    imagecopyresampled(
        $target,
        $source,
        0,
        0,
        intdiv($width - $side, 2),
        intdiv($height - $side, 2),
        PROFILE_PHOTO_SIZE,
        PROFILE_PHOTO_SIZE,
        $side,
        $side
    );

    $publicRoot ??= profile_photo_public_root();
    $directory = $publicRoot . '/' . PROFILE_PHOTO_DIRECTORY;
    if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
        throw new DomainException('Photos cannot be saved right now. Please try again later.');
    }

    $relativePath = PROFILE_PHOTO_DIRECTORY . '/' . bin2hex(random_bytes(16)) . '.jpg';
    if (!imagejpeg($target, $publicRoot . '/' . $relativePath, 85)) {
        throw new DomainException('Photos cannot be saved right now. Please try again later.');
    }

    return $relativePath;
}

/** Remove a stored photo file. Paths that are not ours are ignored. */
function delete_profile_photo_file(?string $path, ?string $publicRoot = null): void
{
    if (!is_profile_photo_path($path)) {
        return;
    }

    $fullPath = ($publicRoot ?? profile_photo_public_root()) . '/' . $path;
    if (is_file($fullPath)) {
        unlink($fullPath);
    }
}

/** Up to two initials, e.g. "Maya Chen" -> "MC", "Lin" -> "L". */
function profile_initials(string $name): string
{
    $words = preg_split('/\s+/u', trim($name), -1, PREG_SPLIT_NO_EMPTY) ?: [];
    $initials = '';
    foreach (array_slice($words, 0, 2) as $word) {
        $initials .= function_exists('mb_substr') ? mb_substr($word, 0, 1) : substr($word, 0, 1);
    }

    $initials = function_exists('mb_strtoupper') ? mb_strtoupper($initials) : strtoupper($initials);

    return $initials !== '' ? $initials : '?';
}

/**
 * HTML for a round avatar: the photo if there is one, otherwise coloured initials.
 * The avatar is decorative because the person's name is always shown beside it.
 *
 * @param array<string, mixed> $profile Needs user_id and display_name; photo_path is optional.
 * @param string $size One of sm, md, lg, xl.
 */
function profile_avatar_html(array $profile, string $size = 'md'): string
{
    $size = in_array($size, ['sm', 'md', 'lg', 'xl'], true) ? $size : 'md';
    $photoPath = $profile['photo_path'] ?? null;

    if (is_profile_photo_path($photoPath)) {
        return sprintf(
            '<img class="avatar avatar-%s" src="%s" alt="" width="%d" height="%d" loading="lazy">',
            $size,
            e(app_url($photoPath)),
            PROFILE_PHOTO_SIZE,
            PROFILE_PHOTO_SIZE
        );
    }

    $colour = PROFILE_AVATAR_COLOURS[(int) ($profile['user_id'] ?? 0) % count(PROFILE_AVATAR_COLOURS)];

    return sprintf(
        '<span class="avatar avatar-%s avatar-initials" style="--avatar-colour: %s" aria-hidden="true">%s</span>',
        $size,
        $colour,
        e(profile_initials((string) ($profile['display_name'] ?? '')))
    );
}
