-- Adds profile photos to a database that was created before this column existed.
-- Run this ONCE on any existing database (for example the class server) in
-- MySQL Workbench. New databases created from schema.sql already have it.
--
-- If you see "Duplicate column name 'photo_filename'", it has already been run.

ALTER TABLE profiles
    ADD COLUMN photo_filename VARCHAR(64) NULL
        COMMENT 'Generated file name in public/uploads/avatars'
        AFTER display_name;
