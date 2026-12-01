<?php
declare(strict_types=1);

// Validates, stores and displays profile photos.
//
// Every upload is decoded and re-encoded as a 400x400 JPEG with GD. This
// - proves the file really is an image (a renamed script cannot get through),
// - strips EXIF metadata such as the GPS location phones add to photos,
// - keeps files small and the same shape everywhere they are shown.
// Files get random names, so users never choose a path or an extension.

const PROFILE_PHOTO_MAX_BYTES = 2 * 1024 * 1024;
const PROFILE_PHOTO_MAX_PIXELS = 16_000_000;
const PROFILE_PHOTO_SIZE = 400;
const PROFILE_PHOTO_ALLOWED_TYPES = [IMAGETYPE_JPEG, IMAGETYPE_PNG, IMAGETYPE_WEBP];
const PROFILE_PHOTO_FILENAME_PATTERN = '/\A[a-f0-9]{32}\.jpg\z/';
const PROFILE_PHOTO_URL_DIRECTORY = 'uploads/avatars';

function profile_photo_directory(): string
{
    return __DIR__ . '/../../public/' . PROFILE_PHOTO_URL_DIRECTORY;
}

function profile_photo_uploads_supported(): bool
{
    return function_exists('imagecreatefromstring') && function_exists('imagejpeg');
}

/**
 * Checks the photo field from $_FILES.
 *
 * Returns ['tmp_path' => string|null, 'error' => string|null].
 * tmp_path is null when no file was chosen.
 */
function validate_profile_photo_upload($file): array
{
    $none = ['tmp_path' => null, 'error' => null];

    if (!is_array($file) || !isset($file['error']) || is_array($file['error'])) {
        return $none;
    }

    $uploadError = (int) $file['error'];

    if ($uploadError === UPLOAD_ERR_NO_FILE) {
        return $none;
    }

    $tooLarge = ['tmp_path' => null, 'error' => 'Profile photo must be 2 MB or smaller.'];

    if ($uploadError === UPLOAD_ERR_INI_SIZE || $uploadError === UPLOAD_ERR_FORM_SIZE) {
        return $tooLarge;
    }

    if ($uploadError !== UPLOAD_ERR_OK || !is_uploaded_file((string) ($file['tmp_name'] ?? ''))) {
        return ['tmp_path' => null, 'error' => 'The profile photo could not be uploaded. Please try again.'];
    }

    if (!profile_photo_uploads_supported()) {
        return ['tmp_path' => null, 'error' => 'Photo uploads are not available on this server yet.'];
    }

    $tmpPath = (string) $file['tmp_name'];

    if (filesize($tmpPath) > PROFILE_PHOTO_MAX_BYTES) {
        return $tooLarge;
    }

    $notImage = ['tmp_path' => null, 'error' => 'Profile photo must be a JPG, PNG or WebP image.'];
    $info = @getimagesize($tmpPath);

    if ($info === false || !in_array($info[2], PROFILE_PHOTO_ALLOWED_TYPES, true)) {
        return $notImage;
    }

    if ($info[0] < 1 || $info[1] < 1 || $info[0] * $info[1] > PROFILE_PHOTO_MAX_PIXELS) {
        return ['tmp_path' => null, 'error' => 'Profile photo is too large. Please use an image under 16 megapixels.'];
    }

    return ['tmp_path' => $tmpPath, 'error' => null];
}

/**
 * Crops the image to a centred square, resizes it, saves it as a JPEG with
 * a random name, and returns that name. Throws RuntimeException on failure.
 */
function store_profile_photo(string $tmpPath): string
{
    $contents = file_get_contents($tmpPath);
    $source = $contents === false ? false : @imagecreatefromstring($contents);

    if ($source === false) {
        throw new RuntimeException('The image could not be read.');
    }

    $source = apply_photo_orientation($source, $tmpPath);
    $width = imagesx($source);
    $height = imagesy($source);
    $side = min($width, $height);
    $size = PROFILE_PHOTO_SIZE;

    $photo = imagecreatetruecolor($size, $size);
    // Transparent PNG areas become white instead of black.
    imagefill($photo, 0, 0, (int) imagecolorallocate($photo, 255, 255, 255));
    imagecopyresampled(
        $photo,
        $source,
        0,
        0,
        intdiv($width - $side, 2),
        intdiv($height - $side, 2),
        $size,
        $size,
        $side,
        $side
    );

    $directory = profile_photo_directory();

    if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
        throw new RuntimeException('The photo folder could not be created.');
    }

    $filename = bin2hex(random_bytes(16)) . '.jpg';

    if (!imagejpeg($photo, $directory . '/' . $filename, 85)) {
        throw new RuntimeException('The photo could not be saved.');
    }

    return $filename;
}

/**
 * Phones store photos sideways and record the rotation in EXIF.
 * Re-encoding drops EXIF, so apply the rotation to the pixels first.
 */
function apply_photo_orientation($image, string $path)
{
    if (!function_exists('exif_read_data')) {
        return $image;
    }

    $exif = @exif_read_data($path);
    $angle = [3 => 180, 6 => -90, 8 => 90][(int) ($exif['Orientation'] ?? 1)] ?? 0;

    if ($angle === 0) {
        return $image;
    }

    $rotated = imagerotate($image, $angle, 0);

    return $rotated === false ? $image : $rotated;
}

/**
 * Deletes a stored photo. Only generated names are accepted, so a value
 * from the database can never point outside the avatars folder.
 */
function delete_profile_photo_file(?string $filename): void
{
    if ($filename === null || preg_match(PROFILE_PHOTO_FILENAME_PATTERN, $filename) !== 1) {
        return;
    }

    $path = profile_photo_directory() . '/' . $filename;

    if (is_file($path)) {
        @unlink($path);
    }
}

function profile_photo_url(?string $filename): ?string
{
    if ($filename === null || preg_match(PROFILE_PHOTO_FILENAME_PATTERN, $filename) !== 1) {
        return null;
    }

    return app_url(PROFILE_PHOTO_URL_DIRECTORY . '/' . $filename);
}

/** Up to two initials, e.g. "Maya Chen" -> "MC". */
function profile_initials(string $name): string
{
    $words = preg_split('/\s+/u', trim($name), -1, PREG_SPLIT_NO_EMPTY) ?: [];
    $initials = '';

    foreach (array_slice($words, 0, 2) as $word) {
        $initials .= mb_strtoupper(mb_substr($word, 0, 1));
    }

    return $initials !== '' ? $initials : '?';
}

/**
 * Returns the HTML for a round avatar: the photo if there is one,
 * otherwise coloured initials. The name is always shown next to the
 * avatar, so the image is decorative (empty alt text).
 *
 * @param string $size 'sm', 'md' or 'lg'
 */
function profile_avatar(?string $photoFilename, string $name, string $size = 'md'): string
{
    $size = in_array($size, ['sm', 'md', 'lg'], true) ? $size : 'md';
    $url = profile_photo_url($photoFilename);

    if ($url !== null) {
        return sprintf(
            '<img class="avatar avatar-%s" src="%s" alt="" width="%d" height="%d" loading="lazy">',
            $size,
            e($url),
            PROFILE_PHOTO_SIZE,
            PROFILE_PHOTO_SIZE
        );
    }

    return sprintf(
        '<span class="avatar avatar-%s avatar-color-%d" aria-hidden="true">%s</span>',
        $size,
        crc32($name) % 6,
        e(profile_initials($name))
    );
}
