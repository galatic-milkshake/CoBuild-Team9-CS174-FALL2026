-- Removes the 50 demo accounts added by seed_demo_users.sql.
-- Foreign keys cascade, so their profiles, skills, interests, saved profiles,
-- connection requests, conversations and messages are removed too, including
-- connections and messages that real users had with them.
-- Accounts from seed.sql (@example.com) and real accounts are not touched.

SELECT COUNT(*) AS demo_users_to_remove
FROM users
WHERE email LIKE '%@demo.example.com';

DELETE FROM users
WHERE email LIKE '%@demo.example.com';
