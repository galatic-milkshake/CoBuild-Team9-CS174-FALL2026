<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/core/helpers.php';
require_once __DIR__ . '/../app/services/profile_photo_service.php';

function check_photo(bool $condition, string $description): void
{
    if (!$condition) {
        throw new RuntimeException($description);
    }
}

/** Expect store_profile_photo() to reject the file with a user-facing message. */
function expect_photo_rejected(array $file, string $publicRoot, string $description): void
{
    try {
        store_profile_photo($file, $publicRoot, false);
    } catch (DomainException $exception) {
        return;
    }

    throw new RuntimeException($description);
}

$workDirectory = sys_get_temp_dir() . '/cobuild-photo-test-' . bin2hex(random_bytes(4));
mkdir($workDirectory);
$publicRoot = $workDirectory . '/public';
mkdir($publicRoot);

try {
    // A wide PNG with transparency becomes a 400x400 JPEG with a random name.
    $wide = imagecreatetruecolor(900, 300);
    imagesavealpha($wide, true);
    imagefill($wide, 0, 0, imagecolorallocatealpha($wide, 0, 0, 0, 127));
    $pngPath = $workDirectory . '/wide.png';
    imagepng($wide, $pngPath);

    $stored = store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $pngPath], $publicRoot, false);
    check_photo(is_profile_photo_path($stored), 'Stored photos use uploads/avatars/<32 hex>.jpg.');
    $storedInfo = getimagesize($publicRoot . '/' . $stored);
    check_photo($storedInfo !== false && $storedInfo[0] === 400 && $storedInfo[1] === 400, 'Photos are cropped and scaled to 400x400.');
    check_photo($storedInfo[2] === IMAGETYPE_JPEG, 'Photos are re-saved as JPEG.');

    $second = store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $pngPath], $publicRoot, false);
    check_photo($second !== $stored, 'Every upload gets a new random name.');

    // A JPEG works too.
    $jpegPath = $workDirectory . '/photo.jpg';
    imagejpeg(imagecreatetruecolor(300, 500), $jpegPath);
    check_photo(is_profile_photo_path(store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $jpegPath], $publicRoot, false)), 'JPEG uploads are accepted.');

    // Text renamed to .jpg, a PHP file, and an empty file are rejected.
    $fakePath = $workDirectory . '/fake.jpg';
    file_put_contents($fakePath, "<?php echo 'not an image';");
    expect_photo_rejected(['error' => UPLOAD_ERR_OK, 'tmp_name' => $fakePath], $publicRoot, 'A PHP file named .jpg must be rejected.');

    $emptyPath = $workDirectory . '/empty.png';
    touch($emptyPath);
    expect_photo_rejected(['error' => UPLOAD_ERR_OK, 'tmp_name' => $emptyPath], $publicRoot, 'An empty file must be rejected.');

    // A GIF is a real image but not an allowed type.
    $gifPath = $workDirectory . '/photo.gif';
    imagegif(imagecreatetruecolor(50, 50), $gifPath);
    expect_photo_rejected(['error' => UPLOAD_ERR_OK, 'tmp_name' => $gifPath], $publicRoot, 'GIF uploads must be rejected.');

    // Files over 2 MB and PHP's own size errors are rejected.
    $bigPath = $workDirectory . '/big.png';
    file_put_contents($bigPath, file_get_contents($pngPath) . str_repeat("\0", PROFILE_PHOTO_MAX_BYTES));
    expect_photo_rejected(['error' => UPLOAD_ERR_OK, 'tmp_name' => $bigPath], $publicRoot, 'Files over 2 MB must be rejected.');
    expect_photo_rejected(['error' => UPLOAD_ERR_INI_SIZE, 'tmp_name' => ''], $publicRoot, 'PHP upload size errors must be rejected.');

    // With the real upload check on, a local file is not accepted as an upload.
    try {
        store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $pngPath], $publicRoot);
        throw new RuntimeException('Only files uploaded through PHP may be stored.');
    } catch (DomainException $exception) {
    }

    // Only paths in our own folder and shape are deleted.
    $outside = $workDirectory . '/keep.txt';
    file_put_contents($outside, 'keep');
    delete_profile_photo_file('../keep.txt', $publicRoot);
    delete_profile_photo_file('uploads/avatars/../../keep.txt', $publicRoot);
    check_photo(is_file($outside), 'Deleting must ignore paths outside uploads/avatars.');
    delete_profile_photo_file($stored, $publicRoot);
    check_photo(!is_file($publicRoot . '/' . $stored), 'A stored photo can be deleted.');

    check_photo(!profile_photo_was_submitted(['error' => UPLOAD_ERR_NO_FILE]), 'An empty file field is not a submission.');
    check_photo(profile_photo_was_submitted(['error' => UPLOAD_ERR_OK]), 'A chosen file is a submission.');

    // Initials avatars.
    check_photo(profile_initials('Maya Chen') === 'MC', 'Two words give two initials.');
    check_photo(profile_initials('  lin  ') === 'L', 'One word gives one initial.');
    check_photo(profile_initials('Élodie Brun Martin') === 'ÉB', 'Initials handle accented letters and stop at two.');
    check_photo(profile_initials('') === '?', 'An empty name falls back to "?".');

    $initialsHtml = profile_avatar_html(['user_id' => 7, 'display_name' => '<b>Sam</b>'], 'md');
    check_photo(str_contains($initialsHtml, 'avatar-initials') && !str_contains($initialsHtml, '<b>'), 'Initials avatars escape the name.');
    $notOurs = profile_avatar_html(['user_id' => 1, 'display_name' => 'X', 'photo_path' => 'https://evil.example/x.jpg'], 'md');
    check_photo(!str_contains($notOurs, '<img'), 'Unexpected photo paths fall back to initials.');
} finally {
    $iterator = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($workDirectory, FilesystemIterator::SKIP_DOTS),
        RecursiveIteratorIterator::CHILD_FIRST
    );
    foreach ($iterator as $item) {
        $item->isDir() ? rmdir($item->getPathname()) : unlink($item->getPathname());
    }
    rmdir($workDirectory);
}

echo "Profile photo tests passed.\n";
