-- CoBuild database schema.
-- Authentication data is kept separate from profile and collaboration data.

CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    last_login_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_users_email UNIQUE (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Profiles (owner: Lin).
-- One profile per user. The profile row is created the first time the user
-- saves the edit-profile form, so a user without a row has not finished setup.
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS profiles (
    user_id INT UNSIGNED PRIMARY KEY,
    display_name VARCHAR(100) NOT NULL,
    headline VARCHAR(160) NULL,
    background TEXT NULL,
    mission TEXT NULL,
    vision TEXT NULL,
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
    availability VARCHAR(255) NULL COMMENT 'Free text, e.g. weekday evenings',
    work_mode ENUM('remote', 'in_person', 'hybrid') NULL,
    working_preferences TEXT NULL,
    campus VARCHAR(100) NULL,
    city VARCHAR(100) NULL,
    contact_email VARCHAR(255) NULL,
    contact_link VARCHAR(255) NULL COMMENT 'e.g. LinkedIn or portfolio URL',
    contact_visibility ENUM('public', 'connections', 'private')
        NOT NULL DEFAULT 'connections',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_profiles_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    INDEX idx_profiles_collaboration_type (collaboration_type),
    INDEX idx_profiles_time_commitment (time_commitment),
    INDEX idx_profiles_campus (campus),
    INDEX idx_profiles_city (city)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- Fixed lists of skills and interests so discovery filters match exactly.
CREATE TABLE IF NOT EXISTS skills (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_skills_name UNIQUE (name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS interests (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    CONSTRAINT uq_interests_name UNIQUE (name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- A skill is either one the user offers or one the user is looking for.
-- The same skill can appear once as 'offered' and once as 'wanted'.
CREATE TABLE IF NOT EXISTS profile_skills (
    user_id INT UNSIGNED NOT NULL,
    skill_id INT UNSIGNED NOT NULL,
    skill_type ENUM('offered', 'wanted') NOT NULL,
    PRIMARY KEY (user_id, skill_id, skill_type),
    CONSTRAINT fk_profile_skills_profile
        FOREIGN KEY (user_id) REFERENCES profiles (user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_profile_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON DELETE CASCADE,
    INDEX idx_profile_skills_lookup (skill_id, skill_type)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS profile_interests (
    user_id INT UNSIGNED NOT NULL,
    interest_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (user_id, interest_id),
    CONSTRAINT fk_profile_interests_profile
        FOREIGN KEY (user_id) REFERENCES profiles (user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_profile_interests_interest
        FOREIGN KEY (interest_id) REFERENCES interests (id)
        ON DELETE CASCADE,
    INDEX idx_profile_interests_interest (interest_id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Reference data required by the edit-profile form and discovery filters.
-- INSERT IGNORE keeps this file safe to run more than once.
-- ---------------------------------------------------------------------------

INSERT IGNORE INTO skills (name) VALUES
    ('Backend Development'),
    ('Business Strategy'),
    ('Content Writing'),
    ('Data Analysis'),
    ('Finance'),
    ('Frontend Development'),
    ('Graphic Design'),
    ('Machine Learning'),
    ('Marketing'),
    ('Mobile Development'),
    ('Product Management'),
    ('Public Speaking'),
    ('Research'),
    ('Sales'),
    ('SQL and Databases'),
    ('UI/UX Design');

INSERT IGNORE INTO interests (name) VALUES
    ('Artificial Intelligence'),
    ('Climate and Sustainability'),
    ('E-commerce'),
    ('Education'),
    ('Fintech'),
    ('Gaming'),
    ('Healthcare'),
    ('Music and Arts'),
    ('Open Source'),
    ('Social Impact'),
    ('Sports and Fitness'),
    ('Travel');
