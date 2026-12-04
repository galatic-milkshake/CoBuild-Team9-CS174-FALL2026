-- Adds "Continue with LinkedIn" sign-in to a database created before it existed.
-- Run this ONCE on any existing database (for example the class server) in
-- MySQL Workbench. New databases created from schema.sql already have these
-- changes. It does not depend on the profile-photo migration.
--
-- If you see "Duplicate column name 'linkedin_id'", it has already been run.

ALTER TABLE users
    MODIFY password_hash VARCHAR(255) NULL
        COMMENT 'NULL for accounts that only sign in with LinkedIn',
    ADD COLUMN linkedin_id VARCHAR(64) NULL
        COMMENT 'LinkedIn OpenID Connect "sub" value'
        AFTER password_hash,
    ADD CONSTRAINT uq_users_linkedin_id UNIQUE (linkedin_id);
