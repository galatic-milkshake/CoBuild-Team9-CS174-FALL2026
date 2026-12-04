# CoBuild

CoBuild is a PHP/MySQL collaboration platform for students. Members create a short profile, maintain an Interest Map, discover compatible collaborators, save profiles, connect, and message accepted connections.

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

   If it existed before profile photos, also run the photo migration once:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/migrations/2026-12-04-profile-photos.sql
   ```

   If it existed before each Interest Map card had its own mission and vision,
   run this once too. It copies each member's old profile mission and vision
   onto their first card:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/migrations/2026-12-05-interest-card-mission-vision.sql
   ```

   And this one, so each saved profile can be filed under the projects it was
   saved for:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/migrations/2026-12-05-saved-profile-groups.sql
   ```

   Photos are saved in `public/uploads/avatars/`, which the app creates on first
   upload. The web server's PHP user must be able to write to `public/uploads/`.

5. Optional: load the 50 demo users and Interest Map cards used to test Discover matching:

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/seed_demo_users.sql
   ```

   Then give each demo account its own headline, background, mission and vision,
   and real Interest Map cards with tags (both scripts are safe to re-run):

   ```bash
   mysql -u YOUR_USER -p YOUR_DATABASE < database/demo_profile_text.sql
   mysql -u YOUR_USER -p YOUR_DATABASE < database/demo_interest_cards.sql
   ```

   To give the demo accounts random illustrated profile pictures (after the
   profile-photos migration in step 4), run from the repository root:

   ```bash
   php database/demo_photos.php
   ```

   It only fills demo accounts that have no photo. Add `--replace` to draw new
   faces for all of them. Real accounts are never changed.

   Demo password: `CoBuild-demo-2026`. For example, sign in as
   `lucas.kim@demo.example.com` and open Discover. The seeded Fintech card
   matches Emily, Ella, Kai, and Leah through shared tags such as `fintech`,
   `payments`, and `startups`.

6. Start a local server from the repository root:

   ```bash
   php -S 127.0.0.1:8080 -t public
   ```

   Open <http://127.0.0.1:8080/>.

For the class server, the public URL is `https://robertnicholson.info/cs174/team9/public/`. Upload `app/`, `public/` and the root `index.html` to the team folder with FileZilla, but do not overwrite the server's `app/config/config.local.php` or `public/uploads/`.

- `index.html` replaces the server's default page, so `https://robertnicholson.info/cs174/team9/` opens CoBuild.
- The class server (nginx) serves `app/` to browsers and ignores `.htaccess`. Every file in `app/` therefore loads `app/core/direct_access_guard.php`, which returns 404 when a browser requests the file directly. The server's own `config.local.php` is not in Git, so add this line once, directly after `<?php`:

  ```php
  require_once __DIR__ . '/../core/direct_access_guard.php';
  ```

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

Manual smoke tests should cover registration, login/logout, profile editing, Interest Map save/reload, Discover filters, save/unsave, connection request/accept/decline, contact visibility, unauthorized conversation access, and message polling.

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
