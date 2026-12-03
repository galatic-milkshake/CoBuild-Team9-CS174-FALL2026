-- Creates the table that records which migrations a database has run.
-- Run this ONCE on any database created before migrations were tracked
-- (for example the class server). New databases created from schema.sql
-- already have it.
--
-- If you see "Duplicate entry '000_create_schema_migrations'", it has already been run.

CREATE TABLE IF NOT EXISTS schema_migrations (
    version VARCHAR(100) PRIMARY KEY,
    applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- Every migration ends by recording itself, only after its changes succeeded.
INSERT INTO schema_migrations (version) VALUES ('000_create_schema_migrations');
