# Security Review

On December 3, 2026, the team ran an attack test against a local copy of CoBuild laid out like the class server (the team folder served as the web root, so `app/` was reachable). The script is `tests/security_test.py`. It runs 29 attacks across the common classes of web vulnerability.

**Result:** before the fixes, 11 attacks succeeded. After the fixes in this branch and PR #30, 28 of 29 are blocked. The one left is an accepted risk (see below).

## What was already safe

These attacks failed before any changes:

| Attack | Why it failed |
| --- | --- |
| SQL injection in login, profile and conversation IDs, Discover filters, the messages API and page numbers (error-, time- and bypass-based) | Every query is a PDO prepared statement with emulation turned off; IDs and filters are validated against allowed values |
| Stored XSS through every profile field, Interest Map interests, tags and custom skills, connection-request notes and messages | All output goes through `e()` (`htmlspecialchars`) |
| Reflected XSS through URL parameters | Parameters are validated and escaped |
| `javascript:` and `data:` contact links, attribute breakout | `is_safe_web_link()` only accepts `http` and `https`, and quotes are escaped |
| CSRF on every state-changing action, with no token or a forged token | Every action requires a session token compared with `hash_equals`; actions reject GET |
| Access control: viewing private contact details, editing another member's profile (mass assignment), saving or requesting yourself, accepting or cancelling someone else's request, opening, reading or posting into another pair's conversation | Every action uses the session's user ID and checks ownership or membership |
| Open redirects through `return_to` and `return_page` | Only fixed values from an allow list are used |
| Session fixation, reusing a session after logout, using a deactivated account | The session ID is regenerated at login and destroyed at logout |
| Malformed input: arrays instead of text, 200 KB messages, invalid UTF-8, huge or negative IDs | Inputs are type-checked and length-limited; no server errors |

## What was fixed

| Finding | Risk | Fix |
| --- | --- | --- |
| No clickjacking protection, Content-Security-Policy, `nosniff` or Referrer-Policy, and the PHP version shown in `X-Powered-By` | Another site could frame CoBuild and trick clicks; password reset tokens in URLs could leak in the `Referer` header | `bootstrap.php` sends a CSP (scripts only from this site, no framing, forms only to this site), `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff` and `Referrer-Policy: same-origin`, and removes `X-Powered-By` |
| The session cookie used `path=/` | Every team's app shares the class server's domain, so browsers sent CoBuild's session cookie to the other teams' apps, whose server code could read it | The cookie path is now the app's own folder, taken from `app.base_url` |
| No limit on password guesses | 30 wrong passwords, then the right one still worked | 5 failed sign-ins per email per IP, and 30 per IP, within 15 minutes. Password reset requests (3 per email) and sign-ups (10 per IP) are limited too. Attempts are stored as SHA-256 hashes in the new `security_attempts` table |
| Sign-in response time showed which emails are registered (174 ms vs 1 ms) | Attackers could build a list of members' emails | Unknown emails are checked against a dummy hash of the same bcrypt cost (now 175 ms vs 176 ms). All password hashes use a fixed cost of 12 |
| Sessions survived a password reset | Someone with a stolen session stayed logged in after the owner reset their password | The session stores a fingerprint of the password hash. Every request checks it and that the account is still active; if either changed, the session ends |
| Files in `app/` were reachable from a browser | `navbar.php` returned a 500 error, partials printed HTML | Fixed in PR #30 |
| Arrays sent instead of text caused PHP warnings in sign-in, sign-up and password reset | Noisy logs | Inputs are checked with `is_string()` |

## Accepted risk

- **Sign-up reveals that an email is registered** ("An account with this email already exists"). Hiding it properly requires email verification, which the team decided not to build for this release. The per-IP sign-up limit makes checking emails in bulk slow.

## Not covered

- **Platform:** other teams' pages on the same domain are the same origin as CoBuild, so their JavaScript could still read CoBuild pages while a member is logged in. Only a separate subdomain prevents this. The cookie path change limits what their server code receives.
- **Transport:** HTTPS is provided by the class server. Set `app.secure_cookies` to `true` in the server's `config.local.php` so the session cookie is never sent over plain HTTP.

## Deploying these fixes

1. Run `database/migrations/2026-12-03-security-attempts.sql` on the server database. If the code is uploaded first, the limits are skipped and an error is logged, but sign-in keeps working.
2. Upload the code.
3. In the server's `app/config/config.local.php`, set `'secure_cookies' => true`.
4. Everyone is signed out once, because the cookie path changed and existing sessions have no password fingerprint.

## Running the test

Only against a local copy, never the class server: the test brute-forces sign-in and writes to the database. Setup steps are at the top of `tests/security_test.py`.
