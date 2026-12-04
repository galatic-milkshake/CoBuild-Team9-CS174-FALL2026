<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// "Continue with LinkedIn" using LinkedIn's OpenID Connect sign-in.
//
// Flow:
//   1. actions/linkedin-login.php stores a random one-time `state` in the session
//      and sends the browser to LinkedIn.
//   2. LinkedIn sends the browser back to actions/linkedin-callback.php with a
//      `code` and the same `state`.
//   3. The callback checks `state`, swaps the code for an access token
//      (server to server, with the client secret), and reads the member's
//      name, email and photo from the userinfo endpoint.
//   4. linkedin_sign_in() logs the member into an existing account or creates one.
//
// Docs: https://learn.microsoft.com/en-us/linkedin/consumer/integrations/self-serve/sign-in-with-linkedin-v2

require_once __DIR__ . '/../repositories/user_repository.php';
require_once __DIR__ . '/profile_photo_service.php';

const LINKEDIN_STATE_LIFETIME_SECONDS = 600;
const LINKEDIN_HTTP_TIMEOUT_SECONDS = 10;

/**
 * Settings from config.local.php merged with LinkedIn's real endpoints.
 * The endpoint keys can be overridden only to test against a local fake.
 */
function linkedin_config(): array
{
    global $config;

    return array_merge([
        'client_id' => '',
        'client_secret' => '',
        'redirect_uri' => '',
        'authorize_url' => 'https://www.linkedin.com/oauth/v2/authorization',
        'token_url' => 'https://www.linkedin.com/oauth/v2/accessToken',
        'userinfo_url' => 'https://api.linkedin.com/v2/userinfo',
        // Photos are only downloaded from LinkedIn's image servers.
        'photo_url_pattern' => '#\Ahttps://([a-z0-9-]+\.)*licdn(-ei)?\.com/#i',
    ], (array) ($config['linkedin'] ?? []));
}

function linkedin_is_enabled(): bool
{
    $settings = linkedin_config();

    return $settings['client_id'] !== ''
        && $settings['client_secret'] !== ''
        && $settings['redirect_uri'] !== ''
        && function_exists('curl_init');
}

/** Creates a one-time state value and returns the LinkedIn sign-in URL. */
function linkedin_authorization_url(): string
{
    $settings = linkedin_config();
    $state = bin2hex(random_bytes(32));
    $_SESSION['linkedin_oauth_state'] = ['value' => $state, 'created_at' => time()];

    return $settings['authorize_url'] . '?' . http_build_query([
        'response_type' => 'code',
        'client_id' => $settings['client_id'],
        'redirect_uri' => $settings['redirect_uri'],
        'state' => $state,
        'scope' => 'openid profile email',
    ], '', '&', PHP_QUERY_RFC3986);
}

/** Checks the returned state against the session. Each state works once. */
function linkedin_state_is_valid($returnedState): bool
{
    $stored = $_SESSION['linkedin_oauth_state'] ?? null;
    unset($_SESSION['linkedin_oauth_state']);

    return is_array($stored)
        && is_string($returnedState)
        && is_string($stored['value'] ?? null)
        && time() - (int) ($stored['created_at'] ?? 0) <= LINKEDIN_STATE_LIFETIME_SECONDS
        && hash_equals($stored['value'], $returnedState);
}

/**
 * Sends an HTTP request and returns [status code, body].
 * Redirects are not followed. Throws RuntimeException on network errors
 * or when the body is larger than $maxBytes.
 */
function linkedin_http(string $method, string $url, array $headers = [], ?string $body = null, int $maxBytes = 1_000_000): array
{
    $handle = curl_init($url);
    $received = '';

    curl_setopt_array($handle, [
        CURLOPT_CUSTOMREQUEST => $method,
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_FOLLOWLOCATION => false,
        CURLOPT_PROTOCOLS => CURLPROTO_HTTPS | CURLPROTO_HTTP,
        CURLOPT_CONNECTTIMEOUT => 5,
        CURLOPT_TIMEOUT => LINKEDIN_HTTP_TIMEOUT_SECONDS,
        CURLOPT_WRITEFUNCTION => static function ($curl, string $chunk) use (&$received, $maxBytes): int {
            $received .= $chunk;

            // Returning a different length makes curl stop the download.
            return strlen($received) > $maxBytes ? 0 : strlen($chunk);
        },
    ]);

    if ($body !== null) {
        curl_setopt($handle, CURLOPT_POSTFIELDS, $body);
    }

    $ok = curl_exec($handle);
    $status = (int) curl_getinfo($handle, CURLINFO_RESPONSE_CODE);
    $error = curl_error($handle);

    if ($ok === false) {
        throw new RuntimeException('LinkedIn request failed: ' . $error);
    }

    return [$status, $received];
}

/**
 * Swaps the authorization code for an access token and returns the member's
 * details: ['sub', 'name', 'email', 'email_verified', 'picture'].
 */
function linkedin_fetch_member(string $code): array
{
    $settings = linkedin_config();

    [$status, $body] = linkedin_http('POST', $settings['token_url'], [
        'Content-Type: application/x-www-form-urlencoded',
        'Accept: application/json',
    ], http_build_query([
        'grant_type' => 'authorization_code',
        'code' => $code,
        'client_id' => $settings['client_id'],
        'client_secret' => $settings['client_secret'],
        'redirect_uri' => $settings['redirect_uri'],
    ]));
    $token = json_decode($body, true);

    if ($status !== 200 || !is_string($token['access_token'] ?? null)) {
        throw new RuntimeException("LinkedIn token request returned HTTP {$status}.");
    }

    [$status, $body] = linkedin_http('GET', $settings['userinfo_url'], [
        'Authorization: Bearer ' . $token['access_token'],
        'Accept: application/json',
    ]);
    $member = json_decode($body, true);

    if ($status !== 200 || !is_array($member) || !is_string($member['sub'] ?? null) || $member['sub'] === '') {
        throw new RuntimeException("LinkedIn userinfo request returned HTTP {$status}.");
    }

    return [
        'sub' => substr($member['sub'], 0, 64),
        'name' => is_string($member['name'] ?? null) ? trim($member['name']) : '',
        'email' => is_string($member['email'] ?? null) ? strtolower(trim($member['email'])) : null,
        'email_verified' => ($member['email_verified'] ?? false) === true,
        'picture' => is_string($member['picture'] ?? null) ? $member['picture'] : null,
    ];
}

/**
 * Finds, links or creates the CoBuild account for a LinkedIn member.
 * Returns ['user_id' => int, 'is_new' => bool].
 * Throws DomainException with a message that is safe to show the user.
 */
function linkedin_sign_in(PDO $pdo, array $member): array
{
    $user = find_user_by_linkedin_id($pdo, $member['sub']);

    if ($user !== null) {
        if (!(bool) $user['is_active']) {
            throw new DomainException('This account has been disabled.');
        }

        return ['user_id' => (int) $user['id'], 'is_new' => false];
    }

    // Matching by email is only safe when LinkedIn has verified it;
    // otherwise someone could claim another person's CoBuild account.
    $email = $member['email'];

    if ($email === null || !$member['email_verified'] || validate_email_address($email) !== [] || strlen($email) > 255) {
        throw new DomainException(
            'Your LinkedIn account does not share a verified email address. Please register with email and password instead.'
        );
    }

    $user = find_user_by_email($pdo, $email);

    if ($user !== null) {
        if (!(bool) $user['is_active']) {
            throw new DomainException('This account has been disabled.');
        }

        if (!link_linkedin_id($pdo, (int) $user['id'], $member['sub'])) {
            throw new DomainException('This email is already linked to a different LinkedIn account.');
        }

        return ['user_id' => (int) $user['id'], 'is_new' => false];
    }

    return ['user_id' => create_linkedin_user($pdo, $email, $member['sub']), 'is_new' => true];
}

/**
 * Downloads the member's LinkedIn photo and stores it exactly like an upload:
 * checked by content, cropped and re-saved as a clean 400x400 JPEG.
 * Returns the stored path (relative to public/), or null if there is no usable photo.
 */
function linkedin_import_photo(?string $pictureUrl): ?string
{
    if ($pictureUrl === null || preg_match(linkedin_config()['photo_url_pattern'], $pictureUrl) !== 1) {
        return null;
    }

    $tmpPath = null;

    try {
        [$status, $body] = linkedin_http('GET', $pictureUrl, [], null, PROFILE_PHOTO_MAX_BYTES);

        if ($status !== 200 || $body === '') {
            return null;
        }

        $tmpPath = tempnam(sys_get_temp_dir(), 'cobuild-li-');
        file_put_contents($tmpPath, $body);

        // The file came from our own download, not a browser upload.
        return store_profile_photo(['error' => UPLOAD_ERR_OK, 'tmp_name' => $tmpPath], null, false);
    } catch (DomainException $exception) {
        // Not a usable image (type, size or dimensions); continue without a photo.
        return null;
    } catch (RuntimeException $exception) {
        error_log('LinkedIn photo import failed: ' . $exception->getMessage());

        return null;
    } finally {
        if ($tmpPath !== null && is_file($tmpPath)) {
            @unlink($tmpPath);
        }
    }
}
