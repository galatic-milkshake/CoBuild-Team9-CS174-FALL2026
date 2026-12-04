-- Adds an optional profile photo to each profile.
-- photo_path is relative to public/, e.g. uploads/avatars/<32 hex chars>.jpg.
-- Run once on databases created before this change (schema.sql already has it).
ALTER TABLE profiles
    ADD COLUMN photo_path VARCHAR(255) NULL AFTER display_name;
