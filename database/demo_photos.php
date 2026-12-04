<?php
declare(strict_types=1);

// Gives every demo account a random illustrated profile picture.
//
// Run from the repository root after the profile-photos migration:
//
//   php database/demo_photos.php            fill demo accounts that have no photo
//   php database/demo_photos.php --replace  draw new pictures for every demo account
//
// Only fictional accounts (@demo.example.com and @example.com) are touched, so
// real people keep their own photo or initials. The faces are drawn here with
// GD, so nothing is downloaded and no real person's face is used. Each picture
// is saved through store_profile_photo(), the same path as a normal upload.

// The class server serves the whole folder, so never run this from a browser.
if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

require_once __DIR__ . '/../app/core/helpers.php';
require_once __DIR__ . '/../app/core/database.php';
require_once __DIR__ . '/../app/repositories/profile_repository.php';
require_once __DIR__ . '/../app/services/profile_photo_service.php';

const DEMO_PHOTO_SCALE = 3; // Draw at 3x, then shrink, for smooth edges.

const DEMO_SKIN_TONES = ['#f8d9bf', '#efc49f', '#dca97e', '#bf8659', '#93603e', '#6c432b'];
const DEMO_HAIR_COLOURS = ['#231915', '#3b261c', '#5c3b25', '#8a5530', '#c9974f', '#1c1c26', '#b14a2a', '#9a9a9a'];
const DEMO_BACKGROUNDS = ['#dcd8f7', '#cdebdc', '#f9dcc9', '#cfe6f2', '#f5e7b0', '#f3d0de', '#e3e0d6'];
const DEMO_SHIRTS = ['#5a4fcf', '#b5472b', '#1d7a4b', '#0f6e7a', '#7a6203', '#a3366b', '#2f3a4a', '#e0b419'];
const DEMO_HAIR_STYLES = ['short', 'short', 'long', 'long', 'bun', 'curly', 'side', 'buzz', 'bob'];

/** Allocate a colour from "#rrggbb", optionally darkened (0-1) and with GD alpha (0-127). */
function demo_colour(GdImage $image, string $hex, float $darken = 0.0, int $alpha = 0): int
{
    [$red, $green, $blue] = array_map('hexdec', str_split(ltrim($hex, '#'), 2));
    $keep = 1 - $darken;

    return imagecolorallocatealpha($image, (int) ($red * $keep), (int) ($green * $keep), (int) ($blue * $keep), $alpha);
}

/** Pick one item using the seeded generator, so a user always gets the same face. */
function demo_pick(array $items): mixed
{
    return $items[mt_rand(0, count($items) - 1)];
}

/** Draw a random face. Coordinates are written for a 400px canvas and scaled up. */
function draw_demo_face(int $seed): GdImage
{
    mt_srand($seed);
    $s = DEMO_PHOTO_SCALE;
    $size = PROFILE_PHOTO_SIZE * $s;
    $image = imagecreatetruecolor($size, $size);
    imagealphablending($image, true);

    $skinHex = demo_pick(DEMO_SKIN_TONES);
    $hairHex = demo_pick(DEMO_HAIR_COLOURS);
    $style = demo_pick(DEMO_HAIR_STYLES);
    $skin = demo_colour($image, $skinHex);
    $skinShade = demo_colour($image, $skinHex, 0.12);
    $skinLine = demo_colour($image, $skinHex, 0.32);
    $hair = demo_colour($image, $hairHex);
    $brow = demo_colour($image, $hairHex, 0.25);
    $ink = demo_colour($image, '#2a2230');

    $ellipse = static fn (int $colour, float $x, float $y, float $w, float $h) =>
        imagefilledellipse($image, (int) ($x * $s), (int) ($y * $s), (int) ($w * $s), (int) ($h * $s), $colour);
    $arc = static function (int $colour, float $x, float $y, float $w, float $h, int $from, int $to, int $thickness) use ($image, $s): void {
        // GD draws thick arcs poorly, so stack thin ones.
        for ($step = 0; $step < $thickness * $s; $step++) {
            imagearc($image, (int) ($x * $s), (int) ($y * $s), (int) ($w * $s) + $step, (int) ($h * $s) + $step, $from, $to, $colour);
        }
    };

    imagefill($image, 0, 0, demo_colour($image, demo_pick(DEMO_BACKGROUNDS)));

    // Hair that falls behind the head and shoulders.
    if ($style === 'long') {
        $ellipse($hair, 200, 245, 226, 300);
    } elseif ($style === 'bob') {
        $ellipse($hair, 200, 205, 214, 210);
    } elseif ($style === 'curly') {
        foreach ([[118, 170], [282, 170], [112, 215], [288, 215], [122, 255], [278, 255]] as [$x, $y]) {
            $ellipse($hair, $x, $y, 58, 58);
        }
    }

    // Neck, shirt and neckline.
    imagefilledrectangle($image, 172 * $s, 250 * $s, 228 * $s, 360 * $s, $skinShade);
    $ellipse(demo_colour($image, demo_pick(DEMO_SHIRTS)), 200, 475, 340, 260);
    imagefilledarc($image, 200 * $s, 345 * $s, 64 * $s, 44 * $s, 0, 180, $skinShade, IMG_ARC_PIE);

    // Ears and head.
    $ellipse($skin, 126, 204, 30, 44);
    $ellipse($skin, 274, 204, 30, 44);
    $ellipse($skin, 200, 192, 150, 180);

    // Hair on top: a large hair shape, then the face redrawn over it, which
    // leaves a curved hairline at the forehead and temples.
    if ($style !== 'buzz') {
        $ellipse($hair, 200, 160, 168, 152);
        $ellipse($skin, 200, 206, 138, 150);
    } else {
        $ellipse($hair, 200, 168, 156, 150);
        $ellipse($skin, 200, 206, 146, 150);
    }

    if ($style === 'bun') {
        $ellipse($hair, 200, 88, 76, 70);
    } elseif ($style === 'curly') {
        foreach ([[140, 112], [170, 94], [200, 88], [230, 94], [260, 112], [126, 140], [274, 140]] as [$x, $y]) {
            $ellipse($hair, $x, $y, 60, 60);
        }
    } elseif ($style === 'side') {
        imagefilledpolygon($image, [
            128 * $s, 150 * $s,
            200 * $s, 104 * $s,
            272 * $s, 140 * $s,
            214 * $s, 150 * $s,
            150 * $s, 176 * $s,
        ], $hair);
    }

    // Brows, eyes with a highlight, nose.
    imagesetthickness($image, 6 * $s);
    imageline($image, 158 * $s, 181 * $s, 184 * $s, 176 * $s, $brow);
    imageline($image, 216 * $s, 176 * $s, 242 * $s, 181 * $s, $brow);
    imagesetthickness($image, 1);
    $white = demo_colour($image, '#ffffff');
    foreach ([172, 228] as $eyeX) {
        $ellipse($ink, $eyeX, 202, 15, 19);
        $ellipse($white, $eyeX + 3, 198, 5, 5);
    }
    $arc($skinLine, 200, 222, 18, 14, 20, 160, 2);

    // Mouth: a closed smile or an open grin.
    if (mt_rand(0, 2) === 0) {
        imagefilledarc($image, 200 * $s, 240 * $s, 46 * $s, 34 * $s, 0, 180, demo_colour($image, '#7a2e35'), IMG_ARC_PIE);
        imagefilledarc($image, 200 * $s, 240 * $s, 40 * $s, 12 * $s, 0, 180, $white, IMG_ARC_PIE);
    } else {
        $arc(demo_colour($image, '#8a3a3f'), 200, 238, 44, 26, 15, 165, 3);
    }

    // Rosy cheeks.
    $blush = demo_colour($image, '#ff7a8a', 0.0, 96);
    $ellipse($blush, 156, 236, 28, 16);
    $ellipse($blush, 244, 236, 28, 16);

    // Glasses for about one in four.
    if (mt_rand(0, 3) === 0) {
        foreach ([172, 228] as $eyeX) {
            $arc($ink, $eyeX, 202, 44, 38, 0, 360, 2);
        }
        imagesetthickness($image, 3 * $s);
        imageline($image, 194 * $s, 200 * $s, 206 * $s, 200 * $s, $ink);
        imagesetthickness($image, 1);
    }

    $final = imagecreatetruecolor(PROFILE_PHOTO_SIZE, PROFILE_PHOTO_SIZE);
    imagecopyresampled($final, $image, 0, 0, 0, 0, PROFILE_PHOTO_SIZE, PROFILE_PHOTO_SIZE, $size, $size);

    return $final;
}

$replace = in_array('--replace', array_slice($argv, 1), true);

$configPath = __DIR__ . '/../app/config/config.local.php';
if (!is_file($configPath)) {
    fwrite(STDERR, "Missing app/config/config.local.php.\n");
    exit(1);
}
$config = require $configPath;
$pdo = create_pdo($config['database']);

if (!profiles_have_photo_column($pdo)) {
    fwrite(STDERR, "Run database/migrations/2026-12-04-profile-photos.sql first.\n");
    exit(1);
}

$accounts = $pdo->query(
    "SELECT p.user_id, p.photo_path
     FROM profiles p
     JOIN users u ON u.id = p.user_id
     WHERE (u.email LIKE '%@demo.example.com' OR u.email LIKE '%@example.com')"
    . ($replace ? '' : ' AND p.photo_path IS NULL')
    . ' ORDER BY p.user_id'
)->fetchAll();

$publicRoot = profile_photo_public_root();
$avatarDirectory = $publicRoot . '/' . PROFILE_PHOTO_DIRECTORY;
$temporaryPath = tempnam(sys_get_temp_dir(), 'cobuild-demo-face-');
$saved = 0;

try {
    foreach ($accounts as $account) {
        $userId = (int) $account['user_id'];
        // A normal run gives each user the same face every time; --replace picks new ones.
        imagepng(draw_demo_face($replace ? random_int(1, PHP_INT_MAX) : $userId * 7919), $temporaryPath);
        $photoPath = store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $temporaryPath], $publicRoot, false);
        chmod($publicRoot . '/' . $photoPath, 0644);
        delete_profile_photo_file(update_profile_photo($pdo, $userId, $photoPath), $publicRoot);
        $saved++;
    }
} finally {
    if (is_string($temporaryPath) && is_file($temporaryPath)) {
        unlink($temporaryPath);
    }
}

// If this script created the avatars folder, give it the same permissions as
// public/uploads, so the web server can still save photos people upload.
if (is_dir($avatarDirectory) && is_dir($publicRoot . '/uploads')) {
    @chmod($avatarDirectory, fileperms($publicRoot . '/uploads') & 0777);
}

echo "Saved {$saved} demo profile picture" . ($saved === 1 ? '' : 's') . ".\n";
