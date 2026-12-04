-- Run once on an existing CoBuild database before (or right after) uploading
-- the code that limits sign-in, sign-up and password reset attempts.
-- Until it runs, the limits are skipped and an error is logged; nothing breaks.
--
-- Stores recent attempts so repeated password guesses and bulk sign-ups can be
-- slowed down. key_hash is a SHA-256 hash of the email or IP address, so the
-- table holds no raw personal data. Rows older than a day are deleted by the app.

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
