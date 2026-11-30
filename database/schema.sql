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

CREATE TABLE IF NOT EXISTS profiles (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    display_name VARCHAR(120) NOT NULL,
    background TEXT NULL,
    mission TEXT NULL,
    vision TEXT NULL,
    availability VARCHAR(120) NULL,
    weekly_time_commitment_hours TINYINT UNSIGNED NULL,
    location VARCHAR(255) NULL,
    working_preferences TEXT NULL,
    contact_visibility ENUM('private', 'connections') NOT NULL DEFAULT 'connections',
    linkedin_url VARCHAR(2048) NULL,
    portfolio_url VARCHAR(2048) NULL,
    website_url VARCHAR(2048) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_profiles_user UNIQUE (user_id),
    CONSTRAINT fk_profiles_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS skills (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    CONSTRAINT uq_skills_name UNIQUE (name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS profile_offered_skills (
    profile_id INT UNSIGNED NOT NULL,
    skill_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (profile_id, skill_id),
    CONSTRAINT fk_offered_skills_profile
        FOREIGN KEY (profile_id) REFERENCES profiles (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_offered_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS profile_desired_skills (
    profile_id INT UNSIGNED NOT NULL,
    skill_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (profile_id, skill_id),
    CONSTRAINT fk_desired_skills_profile
        FOREIGN KEY (profile_id) REFERENCES profiles (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_desired_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS interests (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    CONSTRAINT uq_interests_name UNIQUE (name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS profile_interests (
    profile_id INT UNSIGNED NOT NULL,
    interest_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (profile_id, interest_id),
    CONSTRAINT fk_profile_interests_profile
        FOREIGN KEY (profile_id) REFERENCES profiles (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_profile_interests_interest
        FOREIGN KEY (interest_id) REFERENCES interests (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS collaboration_types (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    CONSTRAINT uq_collaboration_types_name UNIQUE (name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS profile_collaboration_types (
    profile_id INT UNSIGNED NOT NULL,
    collaboration_type_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (profile_id, collaboration_type_id),
    CONSTRAINT fk_profile_collab_types_profile
        FOREIGN KEY (profile_id) REFERENCES profiles (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_profile_collab_types_type
        FOREIGN KEY (collaboration_type_id) REFERENCES collaboration_types (id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS saved_profiles (
    saver_user_id INT UNSIGNED NOT NULL,
    target_user_id INT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (saver_user_id, target_user_id),
    CONSTRAINT fk_saved_profiles_saver
        FOREIGN KEY (saver_user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_saved_profiles_target
        FOREIGN KEY (target_user_id) REFERENCES users (id)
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
