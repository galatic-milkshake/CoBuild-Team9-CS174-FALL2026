-- Lets members file each saved profile under one or more projects (their
-- Interest Map cards) or groups they name themselves.
-- Run once on databases created before this change (schema.sql already has it).
-- Until it runs, saving works as before and Saved profiles are grouped by the
-- interest each person matches best.
CREATE TABLE IF NOT EXISTS saved_profile_groups (
    saver_user_id INT UNSIGNED NOT NULL,
    target_user_id INT UNSIGNED NOT NULL,
    label VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (saver_user_id, target_user_id, label),
    CONSTRAINT fk_saved_profile_groups_saved
        FOREIGN KEY (saver_user_id, target_user_id)
        REFERENCES saved_profiles (saver_user_id, target_user_id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
