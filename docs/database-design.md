# Database Design

This document defines the shared database contract for the MVP. Feature branches should use these table names and relationship rules unless the team agrees on a documented change first.

## Users

The `users` table stores authentication and account-status data. Profile information belongs in `profiles` and its association tables.

| Column | Type | Rules | Purpose |
| --- | --- | --- | --- |
| `id` | `INT UNSIGNED` | Primary key, auto-increment | Identifies the user |
| `email` | `VARCHAR(255)` | Required, unique | Login identifier |
| `password_hash` | `VARCHAR(255)` | Required | Stores a PHP password hash, never a plain-text password |
| `is_active` | `TINYINT(1)` | Required, default `1` | Enables or disables the account |
| `last_login_at` | `DATETIME` | Nullable | Stores the last successful login time |
| `created_at` | `TIMESTAMP` | Required, current timestamp | Account creation time |
| `updated_at` | `TIMESTAMP` | Required, automatically updated | Last account record update |

## Profiles and Lookup Data

The profile schema is owned by Lin's `feature/lin-profile-layout` work and is the source of truth for profile pages, profile repositories, seed data, and discovery filters. This PR intentionally does not define duplicate profile tables. Lin's profile schema must be merged before importing the complete MVP schema.

The profile contract must cover the required MVP fields, including background, mission, vision, availability, time commitment, campus/city, working preferences, contact information, contact visibility, skills, interests, and collaboration types.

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

## Foreign Keys and Deletion

Association rows and user-owned records use cascading deletes where appropriate. Feature services must still enforce authorization before mutations; foreign keys do not replace application-level access checks.
