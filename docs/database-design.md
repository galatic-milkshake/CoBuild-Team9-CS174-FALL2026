# Database Design

This document defines the shared database contract for the MVP. Feature branches should use these table names and relationship rules unless the team agrees on a documented change first.

## Users

The `users` table stores authentication and account-status data. Profile information belongs in `profiles` and its association tables.

| Column | Type | Rules | Purpose |
| --- | --- | --- | --- |
| `id` | `INT UNSIGNED` | Primary key, auto-increment | Identifies the user |
| `email` | `VARCHAR(255)` | Required, unique | Login identifier |
| `password_hash` | `VARCHAR(255)` | Nullable | Stores a PHP password hash, never a plain-text password. `NULL` for accounts that only use LinkedIn |
| `linkedin_id` | `VARCHAR(64)` | Nullable, unique | LinkedIn's member ID (`sub`), set when the account signs in with LinkedIn |
| `is_active` | `TINYINT(1)` | Required, default `1` | Enables or disables the account |
| `last_login_at` | `DATETIME` | Nullable | Stores the last successful login time |
| `created_at` | `TIMESTAMP` | Required, current timestamp | Account creation time |
| `updated_at` | `TIMESTAMP` | Required, automatically updated | Last account record update |

## Profiles and Lookup Data

The profile tables (`profiles`, `skills`, `interests`, `profile_skills` and `profile_interests`) are owned by Lin and documented in [Profiles](#profiles) below. They are the source of truth for profile pages, profile repositories, seed data and discovery filters.

## Saved Profiles

`saved_profiles` stores one bookmark per saver/target pair:

| Column | Purpose |
| --- | --- |
| `saver_user_id` | User who saved the profile |
| `target_user_id` | User whose profile was saved |
| `created_at` | Bookmark creation time |

The composite primary key prevents duplicate saves. The database also enforces distinct saver and target IDs, while the application must reject attempts to save the current user's own profile.

## Connection Requests

`connection_requests` stores one connection lifecycle per user pair. The application must store the lower user ID in `user_low_id` and the higher user ID in `user_high_id`. The unique pair constraint and database checks prevent duplicate or malformed pairs in either direction.

Supported statuses:

- `pending`
- `accepted`
- `declined`
- `canceled`

`requester_user_id` and `recipient_user_id` preserve the direction of the current request. The connection service must validate legal transitions, prevent self-connections, and ensure only the recipient can accept or decline a pending request.

After a request is `declined`, the original requester cannot send another one to the same person. The person who declined may still start a new request later; the row is then reopened as `pending` with the roles swapped. A `canceled` request can be sent again by either person.

## Conversations and Messages

The MVP supports one-to-one conversations. `conversations` stores one row per normalized user pair using `user_low_id` and `user_high_id`. `messages` stores message content and the sending user.

- Only accepted connections may create or access a conversation.
- The sender must be one of the conversation participants.
- The conversation service must verify membership before reading or writing messages.
- Messages are loaded on page refresh first; polling can be added later.

## Authentication Rules

- Use `password_hash()` when creating a user password.
- Use `password_verify()` during login.
- Reject passwords containing null bytes or more than 72 bytes before hashing.
- Never store or display a plain-text password.
- Use prepared statements for all user queries.
- Keep `config.local.php` outside commits and deployment artifacts that are publicly served.

### Continue with LinkedIn (optional)

Email and password stay the main way to register and log in. The LinkedIn button appears only when `linkedin` keys are set in `config.local.php`.

- The flow uses LinkedIn's OpenID Connect sign-in with the scopes `openid profile email`. Code is in `app/services/linkedin_service.php` and `public/actions/linkedin-*.php`.
- Every sign-in gets a random one-time `state` value stored in the session. The callback rejects missing, reused, mismatched or expired (10 minutes) values. This plays the same role as the CSRF token on forms.
- Accounts are found by `linkedin_id`, not by email, because members can change their LinkedIn email.
- First LinkedIn sign-in:
  - If an account already has the same email **and** LinkedIn says the email is verified, LinkedIn is linked to that account. Both login methods then work.
  - If no account has that email, a new one is created with `password_hash = NULL`.
  - If LinkedIn does not share a verified email, sign-in is refused, so nobody can claim another person's account by putting their email on LinkedIn.
- Accounts without a password cannot log in through the password form: `password_verify()` fails on an empty hash.
- A new member is sent to the edit-profile form with their LinkedIn name and photo filled in. Nothing appears in discovery until they save. The login email is **not** copied into the public contact fields.
- The client secret lives only in `config.local.php`. Codes and tokens are never logged or stored.

## Profiles

Owner: Lin. Discovery (Zack) and the contact-visibility rule (shared with Thet Noe) depend on these tables.

### `profiles`

One row per user. The row is created the first time the user saves the edit-profile form. A user without a row has not finished profile setup and should not appear in discovery.

| Column | Type | Rules | Purpose |
| --- | --- | --- | --- |
| `user_id` | `INT UNSIGNED` | Primary key, FK → `users.id`, cascade delete | Owner of the profile |
| `display_name` | `VARCHAR(100)` | Required | Name shown across the site (`users` has no name column) |
| `headline` | `VARCHAR(160)` | Nullable | One-line summary for discovery cards |
| `background` | `TEXT` | Nullable | Education and experience |
| `mission` | `TEXT` | Nullable | What the user wants to build |
| `vision` | `TEXT` | Nullable | Longer-term goal |
| `collaboration_type` | `ENUM` | Nullable; `cofounder`, `project_partner`, `study_partner`, `mentor`, `mentee` | Discovery filter and compatibility |
| `time_commitment` | `ENUM` | Nullable; `under_5`, `5_to_10`, `10_to_20`, `over_20` (hours/week) | Discovery filter and compatibility |
| `availability` | `VARCHAR(255)` | Nullable, free text | e.g. "weekday evenings" |
| `work_mode` | `ENUM` | Nullable; `remote`, `in_person`, `hybrid` | Compatibility (working conditions) |
| `working_preferences` | `TEXT` | Nullable | Communication style, tools, etc. |
| `campus` | `VARCHAR(100)` | Nullable | Discovery filter |
| `city` | `VARCHAR(100)` | Nullable | Discovery filter |
| `contact_email` | `VARCHAR(255)` | Nullable | Contact email, separate from the login email |
| `contact_link` | `VARCHAR(255)` | Nullable | LinkedIn, portfolio, etc. |
| `contact_visibility` | `ENUM` | Required, default `connections`; `public`, `connections`, `private` | Who may see the contact fields |
| `created_at` / `updated_at` | `TIMESTAMP` | Automatic | Audit timestamps |

Indexes: `collaboration_type`, `time_commitment`, `campus` and `city`, for the discovery filters.

### `skills` and `interests`

Fixed lists (`id`, unique `name`). The lists are inserted at the end of `schema.sql`, because the edit-profile form cannot work without them. Users pick from the list instead of typing free text, so filters and matches line up exactly.

### `profile_skills`

| Column | Type | Rules |
| --- | --- | --- |
| `user_id` | `INT UNSIGNED` | FK → `profiles.user_id`, cascade delete |
| `skill_id` | `INT UNSIGNED` | FK → `skills.id` |
| `skill_type` | `ENUM('offered', 'wanted')` | Required |

Primary key `(user_id, skill_id, skill_type)`. A user can both offer and want the same skill. Index `(skill_id, skill_type)` supports "find users who offer X".

### `profile_interests`

Primary key `(user_id, interest_id)`, FKs to `profiles` and `interests`, and an index on `interest_id`.

### Profile Rules

- Only the profile owner may create or edit their profile. `save-profile.php` always uses `current_user_id()` and never takes a user ID from the form.
- Contact fields (`contact_email`, `contact_link`) are shown only when:
  - the viewer is the owner, or
  - `contact_visibility = 'public'`, or
  - `contact_visibility = 'connections'` and the viewer has an **accepted** connection with the owner.
- All other profile fields are visible to any logged-in user.
- Profiles of inactive users (`users.is_active = 0`) are not shown.

### Decisions

- Each user picks **one** collaboration type.
- The profile row is created on the user's first save of the edit-profile form. Registration does not create it. A logged-in user without a profile who opens `profile.php` is sent to `edit-profile.php`.
- The `collaboration_type`, `time_commitment` and `work_mode` values are fixed as listed above.

### Contract with the Connections Module (Thet Noe)

The `connections` visibility rule calls this function if it exists:

```php
// app/repositories/connection_repository.php
function are_connected(PDO $pdo, int $userA, int $userB): bool
```

It must return `true` only for an **accepted** connection, in either direction. Until the function exists, contact details set to `connections` stay hidden from everyone except the owner.

With the `connection_requests` table, sort the two IDs in PHP and bind each placeholder once. Native prepared statements, which `create_pdo()` turns on, reject a named placeholder that is used twice.

```php
$statement = $pdo->prepare(
    "SELECT 1 FROM connection_requests
     WHERE user_low_id = :low AND user_high_id = :high AND status = 'accepted'
     LIMIT 1"
);
$statement->execute(['low' => min($userA, $userB), 'high' => max($userA, $userB)]);

return $statement->fetchColumn() !== false;
```

## Foreign Keys and Deletion

Association rows and user-owned records use cascading deletes where appropriate. Feature services must still enforce authorization before mutations; foreign keys do not replace application-level access checks.
