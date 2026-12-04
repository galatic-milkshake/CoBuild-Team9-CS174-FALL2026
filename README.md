# CoBuild

CoBuild is a PHP/MySQL collaboration platform for students. Members create a short profile, maintain an Interest Map, discover compatible collaborators, save profiles, connect, and message accepted connections.

## Live site and test login

- **Live site:** <https://robertnicholson.info/cs174/team9/public/>
- **Test login:** `lucas.kim@demo.example.com`, password `CoBuild-demo-2026`

Every `@demo.example.com` account from `database/seed_demo_users.sql` uses the same password. They are fictional demo users, not real people. You can also register a new account.

## Requirements and dependencies

- PHP 8.1 or newer with the `pdo_mysql` extension.
- MySQL 8.0 or compatible MariaDB server.
- Apache, Nginx, or PHP's built-in development server.
- A modern browser with JavaScript enabled.
- No Composer or npm dependencies are required. The frontend uses plain PHP, CSS, and JavaScript.

## Installation

1. Clone the repository and enter the project directory.

   ```bash
   git clone https://github.com/galatic-milkshake/CoBuild-Team9-CS174-FALL2026.git
   cd CoBuild-Team9-CS174-FALL2026
   ```

2. Create a local configuration file.

   ```bash
   cp app/config/config.example.php app/config/config.local.php
   ```

   Edit `app/config/config.local.php` with the MySQL host, port, database name, username, password, application base URL, and cookie settings. This file is ignored by Git and must never be committed.

3. Create the database and load the schema.

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/schema.sql
   mysql -u YOUR_USER -p YOUR_DATABASE < database/seed.sql
   ```

4. If the database already existed before the Interest Map feature, run the Interest Map migration once:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/migrations/2026-12-03-interest-map-cards.sql
   ```

5. Optional: load the 50 demo users and Interest Map cards used to test Discover matching:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/seed_demo_users.sql
   ```

   Demo password: `CoBuild-demo-2026`. For example, sign in as
   `lucas.kim@demo.example.com` and open Discover. The seeded Fintech card
   matches Emily, Ella, Kai, and Leah through shared tags such as `fintech`,
   `payments`, and `startups`.

6. Start a local server from the repository root:

   ```bash
   php -S 127.0.0.1:8080 -t public
   ```

   Open <http://127.0.0.1:8080/>.

For the class server, the public URL is `https://robertnicholson.info/cs174/team9/public/`. Upload `app/` and `public/` with FileZilla, but do not overwrite the server's `app/config/config.local.php` or `public/uploads/`.

## Configuration

Configuration lives in `app/config/config.local.php`:

| Setting | Purpose |
| --- | --- |
| `database.host` | MySQL hostname |
| `database.port` | MySQL port, normally `3306` |
| `database.name` | Database name |
| `database.user` / `password` | Database credentials |
| `database.charset` | Use `utf8mb4` |
| `app.base_url` | Empty for the local document root; `/cs174/team9/public` on the class server |
| `app.session_name` | PHP session cookie name |
| `app.secure_cookies` | Enable for HTTPS deployments |

The application creates a PDO connection with exception mode, native prepared statements, and associative fetches.

## Routes and major workflows

The application is served from `public/`.

| Route | Method | Purpose |
| --- | --- | --- |
| `/` or `/index.php` | GET | Landing page |
| `/register.php` | GET/POST | Create an account |
| `/login.php` | GET/POST | Sign in |
| `/dashboard.php` | GET | Member overview |
| `/discover.php` | GET | Search and review collaborator profiles |
| `/profile.php?id=ID` | GET | View a profile and its Interest Map |
| `/edit-profile.php` | GET/POST | Edit About, Location, and Contact details |
| `/interest-map.php` | GET/POST | Edit Interest Map cards, tags, skills, and collaboration preferences |
| `/saved.php` | GET | View saved profiles |
| `/connections.php` | GET | View and manage connection requests |
| `/conversation.php?id=ID` | GET/POST | View and send messages in an accepted connection |
| `/api/messages.php` | GET | Return authorized conversation messages as JSON |

Important state-changing handlers are under `public/actions/`. They require login where appropriate, validate CSRF tokens, validate input on the server, and use PDO prepared statements.

Typical member workflow:

1. Register and log in.
2. Complete the short profile in **Edit profile**.
3. Open **Interest Map**, add one or more interests, tags, offered skills, wanted skills, and collaboration preferences, then select **Save Interest Map**.
4. Use **Discover** to review profiles, open the profile detail modal, save a profile, or send a connection request.
5. After a request is accepted, open the conversation and send messages.

## Testing and validation

Run these checks from the repository root:

```bash
# Syntax-check PHP files that were changed
php -l public/discover.php
php -l public/interest-map.php
php -l public/actions/save-interest-map.php
php -l app/services/profile_service.php
php -l app/repositories/profile_repository.php

# Syntax-check frontend JavaScript
node --check public/assets/js/app.js
node --check public/assets/js/profile-editor.js

# Discovery service tests
php tests/discovery.php

# Whitespace and patch validation
git diff --check
```

Manual smoke tests should cover registration, login/logout, profile editing, Interest Map save/reload, Discover filters, save/unsave, connection request/accept/decline, contact visibility, unauthorized conversation access, and message polling. The full manual test plan is in `docs/manual-tests.md`.

### Workflow test

`tests/workflow_test.py` runs the main workflow over HTTP and prints a PASS or FAIL line for each check. It covers registration, login, the profile gate, Discover, save and unsave, connection requests, messaging, logout, invalid input and unauthorized access. It needs Python 3 and the demo users:

```bash
python3 tests/workflow_test.py https://robertnicholson.info/cs174/team9/public https://robertnicholson.info/cs174/team9
```

It only touches demo accounts, so `database/remove_demo_users.sql` removes anything it creates. The latest results are in `docs/test-results.md`.

## Discover matching

Discover now creates one section for every Interest Map card owned by the signed-in member. Existing accepted connections are excluded. A candidate must share a tag or have a related interest before work mode or location can refine the match. Interest names are user-entered, so matching allows normalized terms, shared meaningful words, and a conservative fuzzy-text fallback instead of requiring exact spelling. Candidates are ranked by shared tags, related interest text, work mode, campus/city, complementary skills, collaboration roles, and time commitment, in that priority order.

Each interest starts as a compact clickable card; opening it reveals the top 10 matches in a horizontal scrolling row. Its **Find more** link reveals the next batch for that interest without changing the other sections. The existing skill, interest, collaboration type, time commitment, and location filters remain optional narrowing filters.

Tags remain stored as JSON in `profile_interest_cards.tags`. If the dataset grows substantially, add normalized child tables such as `profile_interest_card_tags` and `profile_interest_card_skills`, indexed by card, tag, and skill, then move the matching work into indexed `EXISTS` queries.

## Known limitations

- Tags are stored as JSON strings, which is convenient for the current scale but not ideal for indexed SQL matching.
- Custom skills are added to the shared `skills` list; there is no moderation or per-user private skill vocabulary.
- Messages use polling rather than WebSockets or server-sent events.
- Contact details are controlled by visibility settings, but the application does not provide email verification.
- Deployment to the class server is manual through FileZilla and MySQL Workbench; there is no CI/CD deployment pipeline.
- Password reset links are sent with PHP `mail()`, so delivery depends on the hosting server.
- There is no rate limiting on login attempts.

## Credits and outside resources

No third-party PHP or JavaScript libraries are used, and there are no Composer or npm packages.

| Resource | How it is used | Link |
| --- | --- | --- |
| PHP 8 and PDO | Server language and database access | <https://www.php.net/> |
| MySQL 8 | Database | <https://www.mysql.com/> |
| DM Sans, Google Fonts (SIL Open Font License) | Interface typeface, loaded from Google Fonts | <https://fonts.google.com/specimen/DM+Sans> |
| Kerny | Visual inspiration for the interface redesign; no code or assets were copied | TODO: add link |
| Claude (Anthropic), through Claude Code | AI assistant Lin used to help write and review code, write tests and documentation, set up the database and demo data, and draft the final report. The team reviewed and tested all generated work. | <https://www.anthropic.com/claude> |
| TODO: other AI tools, tutorials or code examples | Each team member adds anything they used | |
| GitHub, FileZilla, MySQL Workbench, VS Code | Version control, deployment and database tools | |
