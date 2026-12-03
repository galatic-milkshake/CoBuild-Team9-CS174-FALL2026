-- Run once on an existing CoBuild database before saving the new Interest Map.
-- Existing profiles continue to render through the legacy fallback until they
-- are saved in the new editor.

CREATE TABLE IF NOT EXISTS profile_interest_cards (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    interest_name VARCHAR(100) NOT NULL,
    tags TEXT NULL,
    collaboration_type ENUM(
        'cofounder',
        'project_partner',
        'study_partner',
        'mentor',
        'mentee'
    ) NULL,
    time_commitment ENUM(
        'under_5',
        '5_to_10',
        '10_to_20',
        'over_20'
    ) NULL COMMENT 'Hours per week',
    availability VARCHAR(255) NULL,
    work_mode ENUM('remote', 'in_person', 'hybrid') NULL,
    working_preferences TEXT NULL,
    offered_skills TEXT NULL,
    wanted_skills TEXT NULL,
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_interest_cards_profile
        FOREIGN KEY (user_id) REFERENCES profiles (user_id)
        ON DELETE CASCADE,
    INDEX idx_interest_cards_user_order (user_id, sort_order)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
