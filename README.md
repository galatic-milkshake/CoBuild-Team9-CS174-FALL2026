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

5. Start a local server from the repository root:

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

Manual smoke tests should cover registration, login/logout, profile editing, Interest Map save/reload, Discover filters, save/unsave, connection request/accept/decline, contact visibility, unauthorized conversation access, and message polling.

## Discover matching: current limitation and proposed implementation

The current Discover page filters candidates using the legacy aggregate tables `profile_skills`, `profile_interests`, and profile-level collaboration fields. It does not yet restrict results to people whose **Interest Map cards, interest names, or tags** match the signed-in member's cards. Interest Map data is currently loaded for the profile detail view only.

Recommended first version:

1. Load the viewer's Interest Map cards and normalize interest/tag text with trimmed whitespace and case-folding.
2. Load active candidate cards from `profile_interest_cards`, excluding the viewer and incomplete/disabled accounts.
3. Pair cards and keep a candidate when at least one pair has an exact normalized interest match **or** at least one shared tag.
4. Rank matches rather than treating every result equally. For example: same interest = 5 points, shared tag = 3 points, and shared offered/wanted skill = 1 point.
5. Score candidates before applying pagination. Filtering after the existing `LIMIT/OFFSET` query could produce short pages and skip valid matches.
6. Keep the existing manual filters as optional narrowing filters and show an empty state linking back to Interest Map when the viewer has no cards yet.

The current tags are stored as JSON in `profile_interest_cards.tags`. A simple first implementation can fetch the candidate cards and score them in PHP. For a larger dataset, add normalized child tables such as `profile_interest_card_tags` and `profile_interest_card_skills`, indexed by card, tag, and skill, then perform the match with `EXISTS` queries in SQL.

Before implementation, the team should decide:

- **Any vs. all:** the recommended behavior is any shared interest or tag; requiring every card to match will hide too many useful collaborators.
- **Interest matching:** exact normalized text first; fuzzy matching can create surprising results.
- **Tag matching:** case-insensitive exact tags, not substring matching (`art` should not match `cart`).
- **No Interest Map:** show no personalized matches with a clear prompt to add an Interest Map, or temporarily fall back to legacy Discover results.

## Known limitations

- Discover is not yet personalized by Interest Map card or tag; it uses legacy profile-level aggregates.
- Tags are stored as JSON strings, which is convenient for the current scale but not ideal for indexed SQL matching.
- Custom skills are added to the shared `skills` list; there is no moderation or per-user private skill vocabulary.
- Messages use polling rather than WebSockets or server-sent events.
- Contact details are controlled by visibility settings, but the application does not provide email verification.
- Deployment to the class server is manual through FileZilla and MySQL Workbench; there is no CI/CD deployment pipeline.
