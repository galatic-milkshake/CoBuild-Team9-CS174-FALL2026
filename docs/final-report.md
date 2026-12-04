<div class="report-header" align="center">
  <p><strong>San José State University</strong><br>
  Department of Computer Science</p>

  <h2>CS 174</h2>
  <h2>Server-Side Web Programming</h2>
  <h2>Final Project</h2>
</div>

<hr>

<div class="facts">

| | |
| --- | --- |
| **Team members** | Thu Nhan Truong (Samuel) · Yueh Chung (Lin) Wang · Thet Noe · Zack Zhao |
| **Live application** | <https://robertnicholson.info/cs174/team9/> (the direct application route is `/public/`) |
| **Source code** | <https://github.com/galatic-milkshake/CoBuild-Team9-CS174-FALL2026> |
| **Test login** | `lucas.kim@demo.example.com`, password `CoBuild-demo-2026` |
| **Development option** | Option 1: standalone PHP 8 and JavaScript with MySQL, hosted on the instructor's server |

</div>

## 1. Audience and Problem

CoBuild is designed for college students, initially at SJSU and nearby colleges, who want to find cofounders, project partners, study partners, mentors or mentees. Potential collaborators may already be on the same campus but remain outside one another’s networks. Finding a suitable partner requires more than shared interests: students also need complementary strengths, compatible goals, similar time commitments and working preferences that fit.

For example, a student with software development skills may need a partner familiar with finance or accounting, while a researcher may seek someone who can implement experiments. Group chats can introduce people, but relevant information is often scattered across conversations, making these connections difficult to identify.

CoBuild brings this information into structured profiles and an Interest Map, where members describe what they can contribute and what they need for each interest. Discovery highlights shared interests and complementary skills, with specific explanations of why two people might connect. Members can then save profiles, send personalized connection requests and exchange messages after acceptance. The platform supports mutual discovery, while members assess personal chemistry through conversation.

## 2. Features and main workflow

| Feature | What the member can do | Main routes |
| --- | --- | --- |
| Accounts | Register, log in, log out, and reset a forgotten password through a time-limited emailed link. New members must complete a profile before the rest of the site opens. | `register.php`, `login.php`, `forgot-password.php`, `reset-password.php` |
| Profile | Edit background, mission, vision, collaboration goal, time commitment, availability, work mode, campus, city and contact details. Upload an optional photo with an initials fallback, and choose whether contact details are public, connection-only or private. | `edit-profile.php`, `profile.php?id=` |
| Interest Map | Create a separate card for each project-style interest, with its own mission, vision, user-entered tags, offered and wanted skills, work mode and collaboration preferences. Edit one card without changing the others. | `interest-map.php`, `profile.php` |
| Discover | Browse one ranked section per Interest Map card, view up to ten people first, use **Find more**, apply optional filters through the collapsed **Filters** button, and browse six broad **Discover new interests** categories in place. Users without an Interest Map see sample interest sections. | `discover.php` |
| Saved profiles | Save and unsave profiles. Saved profiles are available as a section inside **Connections** and through the existing saved-profiles route. | `connections.php`, `saved.php`, `actions/toggle-saved.php` |
| Connections | Send a request with a personal message; accept, decline or cancel requests; view incoming, outgoing and accepted connections. | `connections.php`, `actions/send-request.php`, `actions/respond-request.php` |
| Messaging | Send messages only to accepted connections. New messages appear through polling a JSON endpoint. | `conversation.php`, `api/messages.php` |
| Dashboard | View profile strength, counts, requests, messages and top suggested matches. | `dashboard.php` |
| Deployment hardening | Open the team root directly and prevent browser execution of files inside `app/`. | `index.html`, `app/core/direct_access_guard.php` |

**Main workflow:** register → complete profile → build the Interest Map → Discover → save or send a request → the other member accepts → message each other.

## 3. Server-side design

CoBuild uses plain PHP 8 with no framework. The code is separated into layers:

- **`public/`** contains page controllers, form actions and the JSON messages API.
- **`app/services/`** contains business rules such as profile validation, contact visibility, connection state transitions, password reset handling and Discover ranking.
- **`app/repositories/`** contains SQL queries using PDO prepared statements.
- **`app/core/`** and **`app/views/partials/`** provide authentication, CSRF, escaping, validation, flash messages and shared layout.

Forms validate on the server, require CSRF tokens for mutations and use Post/Redirect/Get. JavaScript improves filtering, save/unsave, modals, the Interest Map editor, navigation and message polling, but the server remains authoritative.

The repository's `README.md` documents installation, configuration, migrations, seed data, routes, local testing and class-server deployment. The application remains runnable from a clean checkout without relying on client-side JavaScript for core persistence or authorization.

### Discover matching

For a member's Interest Map card, a candidate must share a normalized tag or have a related interest name before work mode and location can improve the match. Interest names are user-entered, so matching handles case, punctuation, meaningful words and a conservative fuzzy-text fallback. Ranking follows shared tags, related interest, work mode, campus/city, complementary skills, collaboration role and time commitment. Existing accepted connections are excluded. The interface shows the reasons that support a match instead of a single compatibility score.

When a member has no Interest Map, Discover builds sample sections from the system interest list and available candidate cards, then ranks people inside each section using the member's profile preferences. This gives new members something useful to browse before they personalize their own map.

## 4. Data model

MySQL 8 with InnoDB and `utf8mb4` is used. Login data is separated from profile and collaboration data.

| Table | Purpose | Key rules |
| --- | --- | --- |
| `users` | Login email, password hash and active flag | Unique email |
| `password_reset_tokens` | Pending password resets | SHA-256 token hash, one-hour expiry, one-time use and FK to `users` |
| `profiles` | One profile per user | Profile ID is also the user FK; optional `photo_path` stores a generated avatar path |
| `skills`, `interests` | Shared vocabularies | Unique names |
| `profile_skills` | Skills offered or wanted | Composite primary key prevents duplicates |
| `profile_interests` | Legacy/profile-level interests | Composite primary key prevents duplicates |
| `profile_interest_cards` | Interest Map cards | Per-card mission/vision, tags and skill lists; FK to `profiles` |
| `security_attempts` | Short-lived login, registration and password-reset attempt records | Only action/key hashes are stored; rows expire from rate-limit windows |
| `saved_profiles` | Bookmarks | Composite primary key `(saver, target)` and self-save check |
| `connection_requests` | Request lifecycle for each pair | Ordered user IDs and unique pair prevent duplicates |
| `conversations` | One conversation per connected pair | Ordered pair rule and connection authorization |
| `messages` | Message text, sender and timestamp | FKs to conversation and sender |

Foreign keys cascade dependent rows when a user is removed. Changes to an existing database are shipped as migrations, including Interest Map cards, per-card mission/vision, profile photos and security-attempt rate limiting. Profile photo uploads are decoded, cropped, resized and re-encoded as JPEGs before storage; the database stores only the generated relative path.

## 5. Security decisions

| Threat | What CoBuild does |
| --- | --- |
| SQL injection | Database values use PDO prepared statements with emulation disabled. |
| Cross-site scripting | Rendered values pass through `e()` using `htmlspecialchars`. |
| Cross-site request forgery | Every state-changing POST requires a session CSRF token checked with `hash_equals`. |
| Password theft | Passwords use `password_hash`/`password_verify`; null bytes and passwords over 72 bytes are rejected. |
| Account enumeration | Login and forgot-password responses do not reveal whether an email exists. |
| Password-reset abuse | Reset tokens are random, only their SHA-256 hashes are stored, links expire after one hour, and each token works once. Requesting a new link invalidates older links. |
| Password guessing and bulk probing | Failed logins are limited to 5 per email and 30 per IP in 15 minutes; registration and password-reset requests also have IP/key limits. Attempt keys are stored as SHA-256 hashes in `security_attempts`. |
| Session hijacking | Login regenerates the session ID; cookies are HttpOnly and SameSite=Lax, and Secure over HTTPS. |
| Session reuse after password reset | Sessions carry a password-hash fingerprint and are ended when the password changes or the account is deactivated. |
| Missing authorization | Protected pages check the session. Conversations require membership and an accepted connection. Contact details obey the owner's visibility setting. |
| Browser-side security | Responses set a same-origin Content-Security-Policy, deny framing, enable `nosniff`, and set a same-origin Referrer-Policy. The PHP version is removed from `X-Powered-By`. |
| Direct file exposure | Files in `app/` load `direct_access_guard.php`; direct browser requests return 404. The server's ignored `config.local.php` must also include the guard line during deployment. |
| Leaked credentials | Real database credentials remain in ignored `app/config/config.local.php`; only the example configuration is committed. |
| Harassment | A member whose request was declined cannot resend the same request unless the other member initiates a new request. |

## 6. Testing

`docs/manual-tests.md` contains 82 numbered cases across authentication, shared core behavior, profiles, connections, messaging, layout, interactive UI and security. The tests include valid input, malformed input, SQL-injection text, CSRF failures, invalid permissions, photo upload cases and unauthorized access attempts.

Automated checks used during development include:

```text
php tests/discovery.php
php tests/interest_categories.php
php tests/profile_photos.php
python3 tests/security_test.py   # local test copy only; never run against the class server
php -l on every changed PHP file
node --check on changed JavaScript files
git diff --check
```

The security test exercises 29 local attacks; the current security review records 28 blocked attacks and one documented accepted risk: sign-up still reveals that an email is already registered. The team also used local workflow runs covering registration, profile completion, photo upload, Discover, save/unsave, requests, accepted connections, messaging, logout and authorization failures. The live deployment was checked with demo users, including Discover pages, profiles, photos and Interest Map cards.

Deployment hardening was tested locally by confirming that direct requests to files under `app/` return 404 while pages under `public/` continue to run. The root `index.html` was added so the class-server team URL opens CoBuild directly.

## 7. Usability and error handling

The interface keeps the main workflow visible through shared navigation, profile-completion guidance, flash messages and clear empty states. Discover starts with compact Interest Cards, expands only the selected section, presents horizontal match cards and keeps filters collapsed until requested. Each match explains why it appears instead of exposing an unexplained compatibility score. Saved profiles are grouped inside Connections, and users cannot send a second connection request to an accepted connection or see a Connect button for an existing connection.

Server-side validation returns understandable messages for invalid email/password input, profile fields, Interest Map card limits, unsupported links, oversized or invalid photos, malformed IDs, unauthorized actions and message length errors. Post/Redirect/Get prevents duplicate form submissions, and the server re-checks authorization even when JavaScript is disabled or modified.

## 8. Team process and contributions

The contribution summary below combines `docs/team-task-assignment.md` with the Git history. Some commits use account aliases: Samuel's commits use `ntruong0810`, and the message-polling commit uses the `Sky Noe` identity. The assignment plan describes module ownership, while the history identifies who authored the implementation and integration commits.

| Member | Contribution |
| --- | --- |
| **Thu Nhan Truong - Samuel** (`ntruong0810`) | **Foundation and authentication:** created the project skeleton, bootstrap/configuration flow, shared PDO/database contract, registration/login/logout, session protection, CSRF, escaping, redirects, flash messages and validation utilities. **Integration:** coordinated the shared interfaces between profiles, Discover, connections and messaging; integrated the dashboard and the end-to-end workflow from registration through an accepted connection and conversation. **Product features:** implemented connection/messaging integration, save/unsave interactions and the Saved section inside Connections; refined the UI navigation and motion; improved Interest Map editing so cards can be edited independently; implemented the personalized Discover ranking and match reasons; added the forgot-password/reset-password flow with one-time tokens and absolute reset-email links. **Mobile web UI:** refined the Discover touch carousel so mobile swipes advance one profile at a time without the yellow selection effect. **Delivery:** added setup/discovery notes, contributed manual-test and permission coverage, reviewed feature branches and coordinated the final main-branch integration. |
| **Yueh Chung (Lin) Wang** (`ywang395`) | **Profiles and layout:** designed the profile schema and repositories, built profile view/edit pages, contact-visibility rules, shared layout, navbar, flash-message presentation and responsive styling. **Data and demos:** supplied profile/skill/interest seed data, the 50 demo users, richer demo profile text and project-style Interest Map cards so the matching workflow can be demonstrated reliably. **Interest Map and Discover:** added the profile-completion gate, Discover interest categories, the collapsed Filters interaction, smooth in-place category browsing, per-interest mission/vision, project titles on match cards and the current sample-interest experience for users without a map. **Photos:** added optional profile photos with initials fallback, MIME/content validation, size and dimension limits, safe crop/resize/re-encoding, generated paths and demo photo generation. **Security and deployment:** implemented rate limiting and the security-attempt migration, hardened sessions and browser headers, added the root `index.html`, added the `app/` direct-access guard, and documented deployment hardening and security test results. |
| **Thet Noe** (`galatic-milkshake`)| Created the initial repository and was assigned ownership of the Connections and Messaging module. The final history records the message-polling contribution under the `Sky Noe` author identity; the connection/messaging module was later integrated into main during the team's shared integration work. |
| **Zack Zhao** (`ZackZk13`)| Built the initial Discover page, filters, compatibility reasons and saved-profile functionality, then fixed the Discover save endpoint handoff. Contributed the Discovery and Saved manual-test coverage and permission checks.|

Every member's assigned module included frontend, backend, database queries, validation, testing, documentation and pull-request review. The team used separate branches and pull requests rather than committing feature work directly to `main`.

## 9. Requirement coverage and known limitations

The implementation addresses the rubric directly: CoBuild has a substantial multi-user collaboration scope; its main workflows persist data and complete end to end; PHP services and repositories perform server-side processing; forms validate and report errors; MySQL preserves users, profiles, Interest Map cards, saves, requests and messages; authorization, CSRF protection, prepared statements, password hashing, rate limiting and deployment headers address relevant threats; and the README, database design, security review, manual tests and this report document how to run and evaluate the project. The team contribution table identifies both assigned ownership and the Git identities used in the history.

- Email verification is not included. Password reset uses PHP `mail()`, so delivery depends on the class server's mail configuration and may require checking Spam.
- Sign-up still reveals that an email is already registered; hiding that completely would require an email-verification flow. IP rate limiting makes bulk probing slower.
- Interest Map tags are stored as JSON text, which is convenient at class scale but not ideal for indexed matching at larger scale.
- Messages use polling rather than WebSockets or server-sent events.
- Profile photos require the PHP GD extension and writable `public/uploads/avatars/` storage on the server; users without a photo use initials.
- LinkedIn sign-in is intentionally not part of the current release; the team removed the prototype rather than ship an OAuth flow without verified account matching.
- Deployment remains manual through FileZilla and MySQL Workbench. The server's `config.local.php` is intentionally not in Git and requires a one-time direct-access guard edit.
- The 50 demo users are for testing and demonstration only and should be removed before a real launch.

## 10. Outside resources and acknowledgements

| Resource | Use |
| --- | --- |
| PHP 8, PDO and GD | Server language, database access and safe image processing — <https://www.php.net/> |
| MySQL 8 | Database — <https://www.mysql.com/> |
| DM Sans | Interface typeface, loaded from Google Fonts — <https://fonts.google.com/specimen/DM+Sans> |
| Kerny | Visual inspiration for the interface redesign; no code or assets copied. |
| MySQL Workbench | Database administration, schema inspection and EER/data-model diagrams. |
| GitHub, FileZilla and VS Code | Version control, deployment and development. |
| Claude Code and OpenAI Codex | Supported implementation, debugging and documentation. |

No third-party PHP or JavaScript runtime libraries are required; the frontend uses plain PHP, CSS and JavaScript.
