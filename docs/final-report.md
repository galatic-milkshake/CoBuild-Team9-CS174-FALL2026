---
title: "CoBuild: Final Report"
subtitle: "CS 174 Server-Side Web Programming, Fall 2026 · Assignment 6 Team Web Application · Team 9"
---

<div class="facts">

| | |
| --- | --- |
| **Team members** | Samuel <mark>TODO: last name</mark> · Yueh Chung (Lin) Wang · Thet Noe <mark>TODO: confirm full name</mark> · Zack Zhao |
| **Live application** | <https://robertnicholson.info/cs174/team9/public/> |
| **Source code** | <https://github.com/galatic-milkshake/CoBuild-Team9-CS174-FALL2026> |
| **Test login** | `lucas.kim@demo.example.com`, password `CoBuild-demo-2026` (any `@demo.example.com` account works with the same password) |
| **Development option** | Option 1: standalone PHP 8 and JavaScript with MySQL, hosted on the instructor's server |

</div>

## 1. Audience and problem

Students who want to build something, such as a startup idea, a class project, a hackathon entry or a study group, often cannot find the right people to build it with. Classmates are a small pool, group chats and Discord servers are unstructured, and LinkedIn is built around jobs rather than projects. The question students actually have is narrower: *who offers the skills I lack, cares about the same problem, and wants to work the way I do?*

**CoBuild** is a collaboration network for college students. Each member describes what they offer, what they are looking for, what they want to build and how they like to work. CoBuild then suggests compatible people and explains *why* they match, instead of showing an opaque score. Members can save profiles, send a connection request with a personal note and, once the request is accepted, message each other.

The intended users are college students, starting with SJSU and nearby colleges. Each member chooses one collaboration goal: **cofounder**, **project partner**, **study partner**, **mentor** or **mentee**.

## 2. Features and main workflow

| Feature | What the member can do | Main routes |
| --- | --- | --- |
| Accounts | Register, log in and log out. Reset a forgotten password through an emailed link. New members must complete a profile before the rest of the site opens. | `register.php`, `login.php`, `forgot-password.php`, `reset-password.php` |
| Profile | Edit background, mission, vision, collaboration goal, time commitment, availability, work mode, campus, city and contact details. Choose who can see contact details: everyone, accepted connections only, or no one. | `edit-profile.php`, `profile.php?id=` |
| Interest Map | Create a card for each interest, with tags, offered and wanted skills, and the way they want to collaborate on that interest. | `interest-map.php` |
| Discover | Browse ranked matches in one section per Interest Map card, with a "Find more" option, explained reasons to connect, optional filters (skill, interest, goal, time, location) and a "Discover new interests" category view. | `discover.php` |
| Saved profiles | Bookmark profiles to revisit later. | `saved.php`, `actions/toggle-saved.php` |
| Connections | Send a request with a message; accept, decline or cancel; see incoming, outgoing and accepted connections. | `connections.php`, `actions/send-request.php`, `actions/respond-request.php` |
| Messaging | Message an accepted connection. New messages appear through polling a JSON endpoint. | `conversation.php?id=`, `api/messages.php` |
| Dashboard | Overview of the member's profile, requests, connections and suggestions. | `dashboard.php` |

**Main workflow:** register → complete profile → build the Interest Map → Discover → save or send a request → the other member accepts → message each other.

## 3. Server-side design

CoBuild uses plain PHP 8 with no framework, which let the team practise request handling directly. The code is split into layers:

- **`public/`**: one PHP file per page, plus `actions/` for form submissions and `api/` for JSON. These files only read the request, call a service and choose a response.
- **`app/services/`**: business rules, for example legal connection-request transitions, the "declined requester cannot re-send" rule, contact-visibility checks, profile validation and Discover ranking.
- **`app/repositories/`**: all SQL, using PDO prepared statements.
- **`app/core/`** and **`app/views/partials/`**: shared helpers (authentication, CSRF, escaping, validation, flash messages) and layout templates.

Every form posts to an action that validates on the server and then follows the **Post/Redirect/Get** pattern. Success and error messages are shown as flash messages, and form input is kept when validation fails, so users can correct mistakes. Invalid requests receive proper HTTP status codes (404, 405, 422). JavaScript only improves the experience (navigation, profile modals, the Interest Map editor, message polling). Every rule is enforced again on the server.

**Discover matching.** For each of the member's Interest Map cards, a candidate must share a tag or have a related interest name. Interest names are typed freely, so matching normalises case and spacing, compares meaningful words, and falls back on a conservative fuzzy comparison. Candidates are then ranked by shared tags, related interest, work mode, campus or city, complementary skills (what one offers and the other wants), collaboration goal and time commitment. Existing connections are excluded. The page lists the specific reasons for each match instead of a single "compatibility score", which the team decided would be misleading.

## 4. Data model

MySQL 8 with InnoDB and `utf8mb4`. Login data (`users`) is kept separate from profile data (`profiles`).

| Table | Purpose | Key rules |
| --- | --- | --- |
| `users` | Login email, password hash, active flag | Unique email |
| `password_reset_tokens` | Pending password resets | Only a SHA-256 hash of the token is stored; expiry and used time; FK to `users` |
| `profiles` | One profile per user | PK = FK to `users`; ENUMs for goal, time commitment, work mode and contact visibility |
| `skills`, `interests` | Shared vocabularies | Unique names |
| `profile_skills` | Skills a member offers or wants | PK (user, skill, type) |
| `profile_interests` | A member's interests | PK (user, interest) |
| `profile_interest_cards` | Interest Map cards | FK to `profiles`; tags and skill lists stored as JSON text |
| `saved_profiles` | Bookmarks | PK (saver, target); CHECK saver ≠ target |
| `connection_requests` | One request lifecycle per pair of members | `user_low_id < user_high_id` CHECK and UNIQUE pair; status ENUM `pending`, `accepted`, `declined`, `canceled` |
| `conversations` | One conversation per connected pair | Same ordered-pair rule |
| `messages` | Message text, sender, time | FKs to conversation and sender |

**Consistency decisions.** Storing each pair as (lower ID, higher ID) with a unique constraint means the database itself prevents a duplicate request in the opposite direction. The application does not have to rely on catching it. Foreign keys cascade, so deleting a user removes their dependent rows. Composite primary keys prevent duplicate saves, skills and interests. A declined request keeps its row, and only the member who declined may reopen it.

**Seed data and migrations.** `database/schema.sql` creates the current schema. `seed.sql` adds 5 demo accounts, and `seed_demo_users.sql` adds 50 fictional students (all `@demo.example.com`) so Discover, filters and paging can be tested at a realistic size. `remove_demo_users.sql` deletes them. Changes to an existing database ship as files in `database/migrations/`.

## 5. Security decisions

| Threat | What CoBuild does |
| --- | --- |
| SQL injection | Every query uses PDO prepared statements with emulation turned off, so values are always sent separately from the SQL. |
| Cross-site scripting | All output passes through `e()` (`htmlspecialchars` with `ENT_QUOTES`, UTF-8). |
| Cross-site request forgery | A per-session token is required on every POST action and compared with `hash_equals`. |
| Password theft | `password_hash`/`password_verify`. Passwords must be at least 8 characters; passwords over 72 bytes or containing null bytes are rejected, because bcrypt would silently cut them short. |
| Account enumeration | Login always answers "Invalid email or password", and the forgot-password page shows the same message whether or not the email has an account. |
| Password-reset abuse | Reset links carry a random 32-byte token. Only its hash is stored, so a database leak cannot be used to reset passwords. A link works once, expires after an hour, and requesting a new one cancels older ones. |
| Session hijacking | The session ID is regenerated at login. Cookies are `HttpOnly` and `SameSite=Lax`, and `Secure` over HTTPS. Logout destroys the session. |
| Missing authorization | Member pages call `require_login()`. Profile edits always use the session's user ID, never a form field. Only the recipient can accept or decline a request. Conversations check membership and return 404 to anyone else. Messaging requires an accepted connection. Contact details follow the owner's visibility setting. Inactive accounts are hidden. |
| Leaked credentials | Database credentials live only in `app/config/config.local.php`, which Git ignores. The repository contains only `config.example.php`. |
| Information leaks | If configuration or the database connection fails, visitors see only "Service unavailable"; details go to the server's error log. |
| Harassment | A member whose request was declined cannot send another one to the same person. |

Known security gaps are listed in Section 8.

## 6. Testing

- **Manual test plan.** `docs/manual-tests.md` defines 77 cases: authentication 16, profiles 23, connections 10, messaging 7, interface 10, layout 6 and core 5. They cover valid input, invalid input and unauthorized access, for example opening another member's conversation or accepting a request sent to someone else.
- **Automated checks.** `php tests/discovery.php` tests the Discover matching and ranking rules. `php tests/interest_categories.php` tests the "Discover new interests" grouping. Changed files are syntax-checked with `php -l` and `node --check`.
- **Scripted end-to-end runs.** During development, a script registered users and walked the whole workflow against a local MySQL copy: profile, discover, request, accept, decline and message, plus attempts at unauthorized access. These runs found two bugs that were fixed through pull requests: the messages API loaded the wrong file path (PR #12), and a declined requester could send the same request again (PR #17).
- **Workflow test on the live site (December 3).** `tests/workflow_test.py` drives the site over HTTP the way a browser would. It covers registration, login, the profile gate, Discover, saving, connection requests, messaging and logout, including invalid input and unauthorized access. On the live site, **all 39 application checks passed**. The 6 deployment checks failed: the team folder showed the server's default page, and files in `app/` could be requested directly. Both are fixed in PR #30, which passed 45 of 45 on a copy laid out like the server. Full results are in `docs/test-results.md`.
- **A deployment lesson.** Profile photos (PR #15) were uploaded before their database column existed on the server, which broke pages, so the feature was reverted (PR #20). This led to a proposal (PR #23) that records which migrations a database has run and shows a maintenance page instead of errors when one is missing.

<mark>TODO: after PR #30 is uploaded, rerun the workflow test on the live site and update the numbers above (expected 45 of 45). Test the Interest Map editor and password reset by hand.</mark>

## 7. Team process and contributions

The team worked in one GitHub repository. Each task had its own branch and a pull request, reviewed by another member before merging. Database changes were agreed by the team first. 28 pull requests were opened and 24 merged. Responsibilities followed `docs/team-task-assignment.md`.

| Member | Contribution (from the commit and pull-request history) |
| --- | --- |
| **Samuel** | Project skeleton, configuration and README. Shared core utilities (database connection, CSRF, escaping, flash messages, validation). The `users` table and shared database contract. Registration, login, logout and password reset. Connections and messaging implementation, and integrating all modules. Interactive navigation and the two interface redesigns. The Interest Map editor and personalised Discover matching. |
| **Yueh Chung (Lin) Wang** | Profile schema, profile view and edit pages, and contact-visibility rules. Shared layout (header, navbar, footer, responsive CSS). Dashboard profile section and the later dashboard redesign. Demo seed data (5 accounts, then 50 demo users) and the profile and layout manual tests. Fixes for the messages API path and for re-sent declined requests. Requiring new members to finish their profile. "Discover new interests" categories. Profile photos (built, then reverted pending a migration) and migration tracking (PR #23, under review). Deployment and database setup on the class server. |
| **Thet Noe** | Created the repository. Message polling for conversations. <mark>TODO: Thet Noe to add other work, such as the proposal, design, testing, reviews or slides, so this matches what was actually done.</mark> |
| **Zack Zhao** | Discover page and filters, compatibility "reasons to connect", saved profiles and the Saved page. Fix for saving from Discover. <mark>TODO: Zack to confirm or add.</mark> |

<mark>TODO: every member reads this table and agrees it is fair before submission.</mark>

## 8. Known limitations and omitted features

- **Email verification (omitted on purpose).** Email addresses are not confirmed at registration. Requiring it would make registration, a core workflow, depend on the class server delivering email, which it does not guarantee. A production version would send a one-time link that expires.
- **Password-reset email delivery.** Reset links are sent with PHP's `mail()`. If the host does not deliver the message or it lands in spam, the member cannot reset their password. Production would use a dedicated email service.
- **Profile photos (built, then withdrawn).** The upload feature re-encodes images and strips metadata, but it was reverted after the deployment problem in Section 6. It will return once the migration process in PR #23 is adopted.
- **Sign in with LinkedIn (not shipped).** A draft exists (PR #16). Review found that it could attach a LinkedIn login to an existing account registered by someone else with the same unverified email, so it was held back.
- **No login rate limiting.** Repeated password guesses are not slowed down.
- **The `app/` folder sits inside the web folder on the class server.** The server (nginx) ignores `.htaccess`, so every file in `app/` loads a guard that returns 404 when a browser requests it directly (PR #30). Moving `app/` outside the web root would be the cleaner fix where the host allows it. <mark>TODO: delete this line's first sentence if PR #30 is uploaded; otherwise say the fix is ready but not yet deployed.</mark>
- **Scaling.** Interest Map tags are stored as JSON text, which is fine at class scale but cannot be indexed. Messages arrive by polling rather than WebSockets. Deployment is manual through FileZilla and MySQL Workbench.
- **Cold start.** A matching network is only useful once enough people have joined. The 50 demo users exist for testing and demonstration only and would be removed before a real launch. A real launch would start inside one dense group, such as a single course's team formation or a hackathon.

## 9. Outside resources

| Resource | Use | Link |
| --- | --- | --- |
| PHP 8 and PDO | Server language and database access | <https://www.php.net/> |
| MySQL 8 | Database | <https://www.mysql.com/> |
| DM Sans (Google Fonts, SIL Open Font License) | Interface typeface, loaded from Google Fonts | <https://fonts.google.com/specimen/DM+Sans> |
| Kerny | Visual inspiration for the interface redesign; no code or assets copied | <mark>TODO: add link</mark> |
| Claude (Anthropic), through Claude Code | AI assistant used by Lin to help write and review code, write tests and documentation, set up the database and seed data, and draft this report. All generated work was reviewed and tested by the team. | <https://www.anthropic.com/claude> |
| <mark>TODO: other AI tools or tutorials used by Samuel, Thet Noe or Zack</mark> | | |
| GitHub, FileZilla, MySQL Workbench, VS Code | Version control, deployment and database tools | |

No third-party PHP or JavaScript libraries are used; there are no Composer or npm dependencies.
