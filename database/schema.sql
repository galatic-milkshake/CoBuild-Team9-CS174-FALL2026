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

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    token_hash CHAR(64) NOT NULL,
    expires_at DATETIME NOT NULL,
    used_at DATETIME NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_password_reset_token_hash UNIQUE (token_hash),
    CONSTRAINT fk_password_reset_token_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    INDEX idx_password_reset_user_status (user_id, used_at, expires_at)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- Recent sign-in, sign-up and password reset attempts, used to slow down
-- password guessing. key_hash is a SHA-256 hash of an email or IP address.
CREATE TABLE IF NOT EXISTS security_attempts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    action VARCHAR(32) NOT NULL,
    key_hash CHAR(64) NOT NULL,
    attempted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_security_attempts_lookup (action, key_hash, attempted_at),
    INDEX idx_security_attempts_time (attempted_at)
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
    photo_path VARCHAR(255) NULL COMMENT 'Relative to public/, e.g. uploads/avatars/<hex>.jpg',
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

-- Shared lists of skills and interests so discovery filters match exactly.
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

-- Editable interest-map cards. Tags and skill ID lists are stored as JSON
-- text so each card can own its collaboration context without changing the
-- legacy aggregate tables used by discovery filters.
CREATE TABLE IF NOT EXISTS profile_interest_cards (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    interest_name VARCHAR(100) NOT NULL,
    mission TEXT NULL,
    vision TEXT NULL,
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

-- ---------------------------------------------------------------------------
-- Saved profiles, connections and messaging (shared contract, PR #8).
-- ---------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS saved_profiles (
    saver_user_id INT UNSIGNED NOT NULL,
    target_user_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (saver_user_id, target_user_id),
    CONSTRAINT chk_saved_profiles_distinct_users
        CHECK (saver_user_id <> target_user_id),
    CONSTRAINT fk_saved_profiles_saver
        FOREIGN KEY (saver_user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_saved_profiles_target
        FOREIGN KEY (target_user_id) REFERENCES users (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- Projects or groups each saved profile is filed under (see Saved profiles).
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

-- The application stores the lower and higher user IDs for each pair.
-- This makes opposite-direction duplicate requests impossible at the database level.
CREATE TABLE IF NOT EXISTS connection_requests (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_low_id INT UNSIGNED NOT NULL,
    user_high_id INT UNSIGNED NOT NULL,
    requester_user_id INT UNSIGNED NOT NULL,
    recipient_user_id INT UNSIGNED NOT NULL,
    status ENUM('pending', 'accepted', 'declined', 'canceled') NOT NULL DEFAULT 'pending',
    message VARCHAR(1000) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    responded_at DATETIME NULL,
    CONSTRAINT uq_connection_pair UNIQUE (user_low_id, user_high_id),
    CONSTRAINT chk_connection_pair_order
        CHECK (user_low_id < user_high_id),
    CONSTRAINT chk_connection_request_pair_members
        CHECK (
            requester_user_id <> recipient_user_id
            AND requester_user_id IN (user_low_id, user_high_id)
            AND recipient_user_id IN (user_low_id, user_high_id)
        ),
    CONSTRAINT fk_connections_low_user
        FOREIGN KEY (user_low_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_connections_high_user
        FOREIGN KEY (user_high_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_connections_requester
        FOREIGN KEY (requester_user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_connections_recipient
        FOREIGN KEY (recipient_user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    KEY idx_connections_requester (requester_user_id, status),
    KEY idx_connections_recipient (recipient_user_id, status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- Conversations are one-to-one for the MVP. The application stores IDs in sorted order.
CREATE TABLE IF NOT EXISTS conversations (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_low_id INT UNSIGNED NOT NULL,
    user_high_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_conversation_pair UNIQUE (user_low_id, user_high_id),
    CONSTRAINT chk_conversation_pair_order
        CHECK (user_low_id < user_high_id),
    CONSTRAINT fk_conversations_low_user
        FOREIGN KEY (user_low_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_conversations_high_user
        FOREIGN KEY (user_high_id) REFERENCES users (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS messages (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT UNSIGNED NOT NULL,
    sender_user_id INT UNSIGNED NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    read_at DATETIME NULL,
    CONSTRAINT fk_messages_conversation
        FOREIGN KEY (conversation_id) REFERENCES conversations (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_messages_sender
        FOREIGN KEY (sender_user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    KEY idx_messages_conversation_created (conversation_id, created_at),
    KEY idx_messages_sender (sender_user_id)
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
