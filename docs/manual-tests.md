# Manual Tests

## Local Setup

1. Copy `app/config/config.example.php` to `app/config/config.local.php`.
2. Fill in local database values in `config.local.php`.
3. Never commit `config.local.php` or real credentials.
4. Import the approved `database/schema.sql` into the development database, then `database/seed.sql` for demo accounts. Every demo account (listed at the top of `seed.sql`) uses the password `CoBuild-demo-2026`.
5. Start the application from the repository root:

   ```bash
   php -S localhost:8000 -t public
   ```

6. Open `http://localhost:8000` in a browser.

For the instructor-hosted database, `localhost` refers to the instructor's PHP server, not a developer laptop. MySQL Workbench requires the correct remote host and an allowlisted public IP.

## Authentication Tests

| ID | Test | Expected result |
| --- | --- | --- |
| AUTH-01 | Register with a valid email and password | A new account is created and the user receives a success response. |
| AUTH-02 | Register with an existing email | Registration is rejected without creating a duplicate user. |
| AUTH-03 | Register with an invalid email | Server-side validation rejects the request. |
| AUTH-04 | Register with a short password | Server-side validation rejects the request. |
| AUTH-05 | Inspect the database after registration | Only a password hash is stored; the plain-text password is absent. |
| AUTH-06 | Log in with valid credentials | A session is created and the user is redirected to the authenticated area. |
| AUTH-07 | Log in with an incorrect password | Login fails without revealing whether the email or password was wrong. |
| AUTH-08 | Access a protected page while logged out | The user is redirected to the login page. |
| AUTH-09 | Log out and revisit a protected page | The session is invalidated and access is denied. |
| AUTH-10 | Log in and inspect the session ID | The session ID changes after authentication. |
| AUTH-11 | Submit a mutation without a CSRF token | The request is rejected with a safe error response. |
| AUTH-12 | Submit a mutation with an invalid CSRF token | The request is rejected with a safe error response. |
| AUTH-13 | Disable a user and attempt login | Login is rejected for the inactive account. |
| AUTH-14 | Register with a password containing a null byte | Server-side validation rejects the password without calling `password_hash()`. |
| AUTH-15 | Register with a password longer than 72 bytes | Server-side validation rejects the password instead of silently truncating it. |

## Shared Core Smoke Tests

| ID | Test | Expected result |
| --- | --- | --- |
| CORE-01 | Start the app without `config.local.php` | The response is plain `Service unavailable` with HTTP status `500`; no stack trace, file path, username, or connection details are exposed. |
| CORE-02 | Connect with valid PDO settings | The application connects using exceptions, associative fetches, and native prepared statements. |
| CORE-03 | Submit text containing HTML characters | Rendered output is escaped and does not execute as HTML or JavaScript. |
| CORE-04 | Trigger a redirect helper | The browser receives an internal application redirect. |
| CORE-05 | Set and consume a flash message | The message appears once and is removed after it is consumed. |

## Profile Tests

Log in as a demo account from `seed.sql` unless the test says otherwise. Demo user IDs: 1 Maya (contact `public`), 2 Daniel (`connections`), 3 Priya (`public`), 4 Jordan (`private`), 5 Sam (`connections`).

| ID | Test | Expected result |
| --- | --- | --- |
| PROF-01 | Open `profile.php`, `edit-profile.php`, or POST to `actions/save-profile.php` while logged out | Redirected to the login page. |
| PROF-02 | Log in as a new account with no profile and open **My profile** | Redirected to **Create your profile** with an info message. Contact visibility defaults to "Only my accepted connections". |
| PROF-03 | Fill in the form with valid data, tick some skills and interests, and save | "Your profile has been saved." appears and the profile page shows every value. Blank optional fields are stored as `NULL`. |
| PROF-04 | Clear **Display name** and save | Error "Display name is required."; the form keeps the other values typed; the database is unchanged. |
| PROF-05 | Change a select or radio value with browser dev tools (e.g. `collaboration_type=hacker`) and save | Error message; nothing saved. |
| PROF-06 | Enter `javascript:alert(1)` or `ftp://example.com` as the contact link; enter `not-an-email` as the contact email | Each is rejected with a clear error. |
| PROF-07 | Change a skill checkbox value to `99999` or `abc` with dev tools and save | "The selected skills … are not valid."; nothing saved. |
| PROF-08 | Tick 11 interests, or enter a headline longer than 160 characters | Rejected with a limit message. A 100-character name with accented letters is accepted. |
| PROF-09 | Submit the save form with the CSRF token removed; open `actions/save-profile.php` with GET | 403 and 405 respectively; nothing saved. |
| PROF-10 | Add a hidden field `user_id=1` to the form (logged in as someone else) and save | Only the logged-in user's profile changes; Maya's profile is untouched. |
| PROF-11 | Save `<script>alert("x")</script>` as the display name | Shown as text on the profile page, in the browser tab title, and in the edit form; no script runs. |
| PROF-12 | As Daniel, open `profile.php?id=1` (Maya, `public`) | Contact email and link are shown; no **Edit profile** button. |
| PROF-13 | As Maya, open `profile.php?id=2` (Daniel, `connections`, not connected) | Contact hidden: "Contact details are shared with accepted connections only." |
| PROF-14 | As Maya, open `profile.php?id=4` (Jordan, `private`); then log in as Jordan and open **My profile** | Hidden from Maya; Jordan sees their own contact details and "Visible to: Only me". |
| PROF-15 | Open `profile.php?id=abc`, `?id=99999`, `?id=0`, `?id=-1`, `?id[]=1` | "Profile not found" page with HTTP 404. |
| PROF-16 | Set a user's `is_active` to 0 and open their profile | 404; disabled users' profiles are hidden. |
| PROF-17 | After the connections module is merged, accept a connection between Maya and Daniel; as Maya open `profile.php?id=2` | Daniel's contact email is now shown. |
| PROF-18 | Untick all skills and interests and save | The profile shows "None listed."; the old rows are deleted. |
| PROF-19 | Log in as a new account with no profile and open the dashboard | The **Your profile** section says the profile is not created yet and links to **Create your profile**. |
| PROF-20 | Log in as Maya and open the dashboard | The section shows "Maya Chen", her headline, "2 skills offered", "2 skills wanted", "2 interests", the contact visibility, and **View profile** / **Edit profile** links. |

## Layout Tests

| ID | Test | Expected result |
| --- | --- | --- |
| LAYOUT-01 | Open any page that uses the shared layout | Stylesheet loads; header, navbar, and footer appear. |
| LAYOUT-02 | Compare the navbar logged in and logged out | Logged in: Dashboard, Discover, Connections, My profile, Log out. Logged out: Log in, Register. |
| LAYOUT-03 | Open **My profile**, then someone else's profile | "My profile" is highlighted only on your own profile. |
| LAYOUT-04 | Save a profile, then reload the page | The success message appears once and disappears on reload. |
| LAYOUT-05 | Narrow the browser to phone width (about 400 px) | Navbar wraps, two-column sections stack, and nothing scrolls sideways. |
| LAYOUT-06 | Press Tab once on a fresh page | A "Skip to main content" link appears. |

## Security Checks

- [ ] No passwords or database credentials appear in source files, commits, logs, or screenshots.
- [ ] All user queries use PDO prepared statements.
- [ ] All state-changing requests require CSRF validation.
- [ ] All user-controlled output is escaped before rendering.
- [ ] Protected pages verify the current session on the server.
- [ ] Error responses do not expose stack traces, SQL, passwords, or connection details.
- [ ] Missing configuration and database failures return HTTP `500` with a generic message.
- [ ] Passwords containing null bytes or more than 72 bytes are rejected server-side.
- [ ] Users cannot access another user's private data by changing an ID in the URL.

## Browser Debugging

- Use the **Console** tab to identify JavaScript errors.
- Use the **Network** tab to verify request methods, status codes, payloads, and responses.
- Use the **Application** tab to inspect session cookies without exposing their values in screenshots.
- Check the database after each mutation to confirm that the expected record changed.

## Zack Zhao — Discovery, compatibility, and saved profiles

Start with the schema and demo seed in the README. Use separate browser sessions
for the two accounts, or sign out between checks. Run `php tests/discovery.php`
from the repository root for filter validation and matching tests.

| Case | Steps | Expected |
| --- | --- | --- |
| Normal discovery | Sign in as Maya. Open Discover through the dashboard. | Active profiles with completed profiles appear. Maya and private contact fields are absent. |
| Filters | Try an offered skill, interest, collaboration type, location (both campus and city), and a weekly commitment individually. Then combine two filters. | Each card satisfies all selected filters, and the form retains the selections. Skill matches come from offered skills only. |
| Fetch and fallback | Apply filters with JavaScript on. Go back and forward. Repeat with JavaScript off. | The URL and results stay in sync. Both modes support filtering and clearing. |
| Empty results | Search for a campus or city absent from the demo data. | A clear empty state appears with access to the filter form. |
| Invalid values | Request `discover.php?skill[]=1`, use an unknown option ID, send a negative page, and try a city containing an apostrophe. | Malformed filters return 422. The apostrophe is treated literally, with ordinary results or an empty state. Repository review confirms all user-supplied search values are bound parameters. |
| Match explanations | Compare the card reasons to the signed-in profile and at least one candidate. | Each offered/wanted direction is explained independently. Shared interests and compatible work conditions appear only when supported by stored profile data. No overall score appears. |
| Save and remove | Save a result after applying a filter, revisit it under Saved profiles, then remove it. Resubmit the same save once before unsaving. | The original search stays applied after save. The saved list contains one entry. Removing it updates both pages. |
| Permission checks | Open both pages signed out. In a test session, send a save without a CSRF token, try saving your own user ID, and try a target with no active profile. As a second signed-in user, submit an unsave for the first user's saved target. | Signed-out users go to login. Missing CSRF returns 403, saving oneself returns 422, and an unavailable target returns 404. The second user's request leaves the first user's bookmark intact. |
| Connect handoff | With Thet Noe's connections module present, select Connect on a discovery card, enter a personalized message in the profile form, and submit. | The form targets the selected profile. The recipient sees the incoming request. Existing requests display their current state in the same section. |

Compatibility compares free-text availability and working preferences only when
their trimmed text matches, ignoring ASCII case. Weekly commitments match by
the selected band. The Connect button links to the connection section on the
candidate’s profile, where the connections module owns the form and request
states. No database migration is needed.
