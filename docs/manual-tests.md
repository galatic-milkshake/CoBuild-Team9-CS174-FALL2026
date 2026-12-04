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
| AUTH-01 | Register with a valid email and password, then log in | A new account is created and the user is sent to the login page. After logging in, they land on **Create your profile** (not the dashboard). |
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
| AUTH-16 | Use an HTTP development URL with `secure_cookies` enabled, log in, and submit a profile mutation | The session cookie is usable for the current HTTP request; the user is not unexpectedly redirected to login. |
| LI-01 | Leave the `linkedin` keys empty in `config.local.php` and open the login and register pages | No LinkedIn button is shown. Opening `actions/linkedin-login.php` directly shows "not available". |
| LI-02 | With keys set, click **Continue with LinkedIn** as a new member and approve | A new account is created and logged in. The edit form opens with the LinkedIn name and photo, and the contact email is empty. |
| LI-03 | Before saving, open **Discover** as another user | The new member is not listed until they save their profile. |
| LI-04 | Click **Cancel** on LinkedIn's page | Back on the login page with "LinkedIn sign-in was cancelled." and nobody logged in. |
| LI-05 | Sign out, then use **Continue with LinkedIn** again | The same account is logged in; no duplicate user is created. |
| LI-06 | Register with email and password, then use **Continue with LinkedIn** with the same verified email | LinkedIn is linked to the existing account. Both login methods work afterwards. |
| LI-07 | Open `actions/linkedin-callback.php?code=x&state=forged`, or reuse an old callback URL | "expired or was not started on this site"; nobody is logged in. |
| LI-08 | Log in on the password form with a LinkedIn-only account's email and any password, including an empty one | "Invalid email or password." |
| LI-09 | Disable a LinkedIn-only user (`is_active = 0`) and sign in with LinkedIn | "This account has been disabled." |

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
| PROF-19 | Log in as an account with no profile, then open Dashboard, Discover, Saved, or Connections | Login lands on **Create your profile**, and each page redirects back there with "Please complete your profile to continue." There is no **Cancel** button, and the navbar shows only **Log out**. Saving with a blank display name is rejected; saving with no interests succeeds. |
| PROF-20 | Log in as Maya and open the dashboard | The greeting says "Hi, Maya Chen" with her headline and counts for connections, saved, requests and unread messages (each links to its page). **Top matches for you** lists up to 4 people with the interest they match and a reason. **Profile strength** shows 100% with every item ticked. |
| PROF-24 | Log in as a user with a pending incoming request (in the demo data, Daniel has one from Samuel), open the dashboard, and click **Accept** | The request appears under **Needs your attention**. After Accept you stay on the dashboard with "Connection request accepted.", the connections count goes up, and the request is gone. |
| PROF-25 | As a user with unread messages, open the dashboard and click **Reply** | The conversation appears under **Needs your attention** with the unread count and the newest message; Reply opens it. After reading, the item disappears from the dashboard. |
| PROF-26 | As a user with an empty headline and no interests, open the dashboard | **Profile strength** is below 100% and the missing items link to the matching field on Edit profile or to the Interest Map. **Top matches** asks the user to build their Interest Map. |
| PROF-27 | On your own profile, click **Delete** on one interest card; first choose Cancel, then repeat and confirm | Cancel keeps the interest. Confirming shows 'Deleted "…" from your Interest Map.' and only that card is gone; other interests and profile details stay. Other members' profiles show no Delete button. A GET to `actions/delete-interest.php` returns 405 and a POST without the CSRF token returns 403. |
| PROF-28 | As Maya, open **My profile** and click **Discover people** on the Education card | Discover opens scrolled to the Education section, which is expanded while Fintech stays closed. The buttons line up at the bottom of both cards; other members' profiles have no Discover people button. |
| PROF-29 | On **Edit profile**, click **Upload photo**, choose a JPG/PNG/WebP under 2 MB and save | The preview updates before saving. After saving, the photo shows on My profile, the dashboard banner and other members' Discover cards. The stored file is a 400×400 JPEG with a random name in `public/uploads/avatars/`. |
| PROF-30 | Upload a different photo; then tick **Remove photo** and save | The old file is deleted when it is replaced. Removing deletes the file and shows the coloured initials avatar again. |
| PROF-31 | Try a GIF, a text file renamed `.jpg`, and an image over 2 MB | Each is rejected with a clear message ("Please choose a JPG, PNG or WebP image." or "Your photo must be 2 MB or smaller."); nothing is saved. Run `php tests/profile_photos.php` for the automated checks. |

## Connections and Messaging Tests

Log in as two different active demo accounts from `seed.sql` when a test needs both sides of a connection.

| ID | Test | Expected result |
| --- | --- | --- |
| CONN-01 | Open another member's profile and send a request with a message | The request is created as `pending` and appears in the recipient's incoming list. |
| CONN-02 | Send a second request for the same pair, including from the opposite direction | The request is rejected without creating a duplicate row. |
| CONN-03 | Accept an incoming request | The request becomes `accepted` and both users see the connection. |
| CONN-04 | Decline an incoming request | The request becomes `declined` and no conversation is created. |
| CONN-05 | Cancel an outgoing pending request | The request becomes `canceled` and is no longer shown as pending. |
| CONN-06 | Submit an empty or overlong connection message | The request is rejected with a validation message. |
| CONN-07 | Try to accept, decline, or cancel another user's request by changing the request ID | The action is rejected and the request remains unchanged. |
| CONN-08 | Remove the CSRF token from a connection mutation | The request returns 403 and no state changes. |
| CONN-09 | After CONN-04, open the decliner's profile as the original sender; then POST to `actions/send-request.php` directly | The profile says the earlier request was declined and shows no request form. The direct POST is rejected and the request stays `declined`. |
| CONN-10 | After CONN-04, the person who declined opens the sender's profile and sends a request | Allowed: the request becomes `pending` with the roles swapped, and appears in the original sender's incoming list. |
| MSG-01 | Open a conversation with an accepted connection | The conversation page loads and lists messages for the two participants. |
| MSG-02 | Open a conversation as a non-participant or before the request is accepted | The conversation is unavailable and no messages are exposed. |
| MSG-03 | Send a valid message in an accepted conversation | The message is stored and appears after redirecting back to the conversation. |
| MSG-04 | Submit an empty or overlong message | The message is rejected and no row is inserted. |
| MSG-05 | Call `api/messages.php` for an authorized conversation | JSON contains only that conversation's messages. |
| MSG-06 | Call `api/messages.php` without authentication or for another conversation | The API returns 401 or 404 without message data. |
| MSG-07 | Remove the CSRF token from the message form | The request returns 403 and no message is inserted. |

## Layout Tests

| ID | Test | Expected result |
| --- | --- | --- |
| LAYOUT-01 | Open any page that uses the shared layout | Stylesheet loads; header, navbar, and footer appear. |
| LAYOUT-02 | Compare the navbar logged in and logged out | Logged in: Dashboard, Discover, Connections, My profile, Log out. Logged out: Log in, Register. |
| LAYOUT-03 | Open **My profile**, then someone else's profile | "My profile" is highlighted only on your own profile. |
| LAYOUT-04 | Save a profile, then reload the page | The success message appears once and disappears on reload. |
| LAYOUT-05 | Narrow the browser to phone width (about 400 px) | Navbar wraps, two-column sections stack, and nothing scrolls sideways. |
| LAYOUT-06 | Press Tab once on a fresh page | A "Skip to main content" link appears. |

## Interactive UI Tests

| ID | Test | Expected result |
| --- | --- | --- |
| UI-01 | At a phone width, activate **Menu**, then activate it again | The navigation opens and closes without leaving the page; `aria-expanded` changes between `false` and `true`. |
| UI-02 | Open the mobile menu and press `Escape` | The menu closes and keyboard focus returns to the **Menu** button. |
| UI-03 | On Discover, save a profile with JavaScript enabled | The save request completes without a full-page reload, the button changes to **Unsave**, and a success message appears. |
| UI-04 | On Saved profiles, unsave a profile with JavaScript enabled | The request completes without a full-page reload and the profile card is removed; an empty-state message appears when it was the last card. |
| UI-05 | Disable JavaScript and submit Save/Unsave normally | The form still submits through the server and the redirect/flash-message flow works. |
| UI-06 | Submit Save/Unsave twice quickly | Only one request is sent while the first request is pending; the button is disabled and announces an updating state. |
| UI-07 | Use browser developer tools to make the save endpoint return an error | The card remains usable, an error message is shown, and the button is re-enabled. |
| UI-08 | Expire the session, then use Save/Unsave with JavaScript enabled | An inline session-expired message appears; the page does not silently navigate to a login page. |
| UI-09 | Sign in as Maya. In Discover, save Daniel, reload to confirm **Unsave**, then unsave him. Filter by Santa Clara and repeat on the newly displayed card with the Network tab open. | Each click sends one POST to the app’s `actions/toggle-saved.php`. Its fields include `target_id`, `action`, and `csrf_token`. The endpoint returns 200 JSON, the page stays on Discover, and Saved profiles reflects the change after reload. |
| UI-10 | While signed in, remove the hidden CSRF token from one Save form in your local test browser, then submit it. | The POST returns 403, the card shows an inline error, and Saved profiles has no new entry. Reload Discover and retry with the fresh form to save successfully. |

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
and `php tests/interest_categories.php` from the repository root for filter
validation, matching and category keyword tests.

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
| Discover new interests | Sign in as Maya and scroll Discover below the interest groups. | Six category tiles appear in two columns and three rows (Art & Design, Tech & Science, Business, Education, Health & Lifestyle, Social Impact), each with a people count. This also shows for a user with no Interest Map. |
| Browse a category | Click **Tech & Science**, then **Close category**; click a tile, apply a filter, and save a card. | The tile is highlighted and the people whose interests or tags match it appear below with an "Into: …" line. Closing hides them. The category stays selected after filtering and saving. `discover.php?category=unknown` shows the grid with no category open. |
| Tag suggestions | Sign in as a new user, save a profile, and open **Interest Map**. Add an interest such as "Knitting" with the tag "yarn", save, and open Discover. Then click **Add one of these tags** and pick a suggested tag such as "fintech". | The editor shows a tip and "Tags with matches" chips with people counts under Tags (no suggestions under the Interest name); clicking a chip adds the tag. On Discover the no-match interest shows the tip with suggested tags. After adding one, that interest lists matches ("Shared tag: …") and the tip disappears. |

Compatibility compares free-text availability and working preferences only when
their trimmed text matches, ignoring ASCII case. Weekly commitments match by
the selected band. The Connect button links to the connection section on the
candidate’s profile, where the connections module owns the form and request
states. No database migration is needed.
