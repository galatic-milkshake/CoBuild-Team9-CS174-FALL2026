# Database Design

## Users

The `users` table stores only authentication and account-status data. Profile information such as skills, interests, mission, and location belongs in separate profile tables.

| Column | Type | Rules | Purpose |
| --- | --- | --- | --- |
| `id` | `INT UNSIGNED` | Primary key, auto-increment | Identifies the user |
| `email` | `VARCHAR(255)` | Required, unique | Login identifier |
| `password_hash` | `VARCHAR(255)` | Required | Stores a PHP password hash, never a plain-text password |
| `is_active` | `TINYINT(1)` | Required, default `1` | Enables or disables the account |
| `last_login_at` | `DATETIME` | Nullable | Stores the last successful login time |
| `created_at` | `TIMESTAMP` | Required, current timestamp | Account creation time |
| `updated_at` | `TIMESTAMP` | Required, automatically updated | Last account record update |

### Authentication Rules

- Use `password_hash()` when creating a user password.
- Use `password_verify()` during login.
- Never store or display a plain-text password.
- Use prepared statements for all user queries.
- Treat email uniqueness as a database constraint and also validate it before inserting.
- Create profile records separately and reference `users.id` with a foreign key.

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
