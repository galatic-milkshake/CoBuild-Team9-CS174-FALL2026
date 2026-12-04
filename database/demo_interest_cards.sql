-- Real Interest Map cards with specific tags for the 5 seed accounts and 50 demo accounts.
-- Tags overlap between people on purpose, so Discover shows shared-tag matches and
-- the "Tags with matches" suggestions have plenty to offer.
-- Each card copies the person's collaboration settings and offered/wanted skills.
-- Run after seed.sql, seed_demo_users.sql and the interest-map migration.
-- Safe to run more than once: it replaces the cards of these accounts only.

START TRANSACTION;

DELETE c FROM profile_interest_cards c
INNER JOIN users u ON u.id = c.user_id
WHERE u.email IN (
    'maya.chen@example.com',
    'daniel.ortiz@example.com',
    'priya.nair@example.com',
    'jordan.lee@example.com',
    'sam.rivera@example.com',
    'aiden.park@demo.example.com',
    'sofia.martinez@demo.example.com',
    'ethan.nguyen@demo.example.com',
    'olivia.patel@demo.example.com',
    'lucas.kim@demo.example.com',
    'emma.johnson@demo.example.com',
    'noah.garcia@demo.example.com',
    'ava.thompson@demo.example.com',
    'liam.tran@demo.example.com',
    'isabella.rossi@demo.example.com',
    'mateo.hernandez@demo.example.com',
    'mia.wong@demo.example.com',
    'elijah.brooks@demo.example.com',
    'harper.singh@demo.example.com',
    'james.okafor@demo.example.com',
    'amelia.lopez@demo.example.com',
    'benjamin.cho@demo.example.com',
    'charlotte.reyes@demo.example.com',
    'henry.adeyemi@demo.example.com',
    'evelyn.shah@demo.example.com',
    'alexander.lin@demo.example.com',
    'abigail.flores@demo.example.com',
    'daniel.kowalski@demo.example.com',
    'emily.ramirez@demo.example.com',
    'michael.huang@demo.example.com',
    'ella.fischer@demo.example.com',
    'sebastian.cruz@demo.example.com',
    'scarlett.mehta@demo.example.com',
    'jack.sullivan@demo.example.com',
    'grace.tanaka@demo.example.com',
    'owen.ibrahim@demo.example.com',
    'chloe.bennett@demo.example.com',
    'gabriel.silva@demo.example.com',
    'zoe.kaur@demo.example.com',
    'leo.petrov@demo.example.com',
    'lily.nakamura@demo.example.com',
    'ryan.castillo@demo.example.com',
    'hannah.osei@demo.example.com',
    'nathan.vu@demo.example.com',
    'aria.gupta@demo.example.com',
    'isaac.moreno@demo.example.com',
    'layla.haddad@demo.example.com',
    'caleb.wright@demo.example.com',
    'nora.jensen@demo.example.com',
    'adrian.le@demo.example.com',
    'maya.robinson@demo.example.com',
    'julian.ortega@demo.example.com',
    'ruby.chang@demo.example.com',
    'kai.mitchell@demo.example.com',
    'leah.abramov@demo.example.com'
);

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "payments", "budgeting", "open banking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["financial literacy", "edtech", "students"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["volunteering", "nonprofits", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["graphic design", "posters", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "machine learning", "data science", "mentoring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["mentoring", "first-gen students", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["climate tech", "sustainability", "energy", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["community", "campus programs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["game dev", "mobile apps", "unity"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["study group", "mobile apps", "learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "machine learning", "edtech", "study tools"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["edtech", "quizzes", "study tools"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["soccer", "coaching"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["telehealth", "clinics", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["shopify", "sustainable fashion", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["sustainability", "sustainable fashion"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "machine learning", "edtech", "product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ethan.nguyen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["edtech", "study planning", "ux research"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ethan.nguyen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["sustainability", "energy", "mobile apps", "campus"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["health apps", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "community growth"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "payments", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lucas.kim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["e-commerce", "payments", "merch", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lucas.kim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["fitness", "workouts", "branding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "recommendations"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["online boutiques", "branding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["volunteering", "nonprofits", "food bank", "accessibility"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["service trips", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["web games", "accessibility"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["education", "edtech", "learning", "plain language"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["first-gen students", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "budgeting", "personal finance", "apis"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'liam.tran@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["machine learning", "expense tracking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'liam.tran@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["marketplace", "small business", "instagram shops", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["mutual aid", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["payments"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["climate data", "data visualization", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mateo.hernandez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["installations", "graphic design", "posters"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mateo.hernandez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "machine learning", "computer vision"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["pose detection", "dance", "fitness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["mentoring", "women in tech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["health apps", "medication reminders", "athletes"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["track", "recovery", "athletes"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "nutrition"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["party games", "game jams", "product management"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'harper.singh@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "generative ai"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'harper.singh@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["health literacy", "insurance", "clinics", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["plain language", "tutoring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["content writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["study abroad", "group trips", "budgeting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'amelia.lopez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["budgeting", "split costs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'amelia.lopez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["browser games", "game dev", "ai art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["online store", "frontend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["generative ai", "ai art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["sales data", "analytics", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'charlotte.reyes@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["data", "sql", "dashboards"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'charlotte.reyes@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "user research", "roadmaps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'henry.adeyemi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["course planning", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'henry.adeyemi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["sustainable fashion", "storefronts", "web performance"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'evelyn.shah@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["carbon footprint", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'evelyn.shah@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["dj", "live events", "live music"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["fitness", "running", "charity 5k"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["wellness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["marketplace", "textbooks", "resale", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'abigail.flores@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["textbooks", "students"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'abigail.flores@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "healthcare", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["symptom checker", "patient intake"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "healthcare"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "payments", "financial inclusion", "credit building"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["medical bills", "financial inclusion"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["live music"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["nonprofits", "data science", "forecasting", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'michael.huang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["travel safety", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'michael.huang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "payments", "product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["financial literacy", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["guitar", "live music", "setlists", "bands"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["tour planning", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["indie games", "game dev", "game servers"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "backend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["storefront", "indie games"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["climate tech", "air quality", "energy", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["game ai", "educational games"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["machine learning", "recommendations"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["geography", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["basketball", "youth sports", "fundraising"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["payments", "fundraising"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["youth sports", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["travel guides", "reviews", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["game reviews", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["product reviews", "copywriting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["educational games", "mobile apps", "game dev"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["language learning", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["language learning", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["party games", "game dev", "product management"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'zoe.kaur@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'zoe.kaur@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["personal training", "fitness", "coaching"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leo.petrov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "fitness", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leo.petrov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["education", "edtech", "learning", "dashboards"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lily.nakamura@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "learning analytics", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lily.nakamura@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["clinics", "scheduling", "apis", "telehealth"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ryan.castillo@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["tutoring", "scheduling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ryan.castillo@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["esports", "tournaments", "hackathon"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "tournaments"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["esports", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["music production", "festivals", "crowdfunding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nathan.vu@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "crowdfunding", "music production"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nathan.vu@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["pharmacy", "machine learning", "forecasting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aria.gupta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["online pharmacy", "demand forecasting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aria.gupta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["carbon footprint", "shipping", "sustainability", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isaac.moreno@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-commerce', '["shipping", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isaac.moreno@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Gaming', '["matchmaking", "game dev", "backend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["travel games", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "game ai"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["budget travel", "maps", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "maps", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Artificial Intelligence', '["ai", "trip planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["drawing", "illustration", "art lessons"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open Source', '["open source", "tutorials"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["art lessons", "tutorials"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["live music", "festivals", "events"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["nonprofits", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["touring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["climate data", "dashboards", "nonprofits"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Music and Arts', '["violin", "orchestra"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["nonprofits", "public speaking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Healthcare', '["health education", "teens", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'julian.ortega@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Education', '["tutoring", "health education"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'julian.ortega@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sports and Fitness', '["running", "marathon", "training plans", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ruby.chang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel', '["running routes", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ruby.chang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "data", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'kai.mitchell@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate and Sustainability', '["climate tech", "green investing", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'kai.mitchell@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fintech', '["fintech", "payments", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leah.abramov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Social Impact', '["financial literacy", "budgeting", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leah.abramov@demo.example.com';

-- Keep the interest list used by filters and cards in sync with the new cards.
INSERT IGNORE INTO interests (name)
SELECT DISTINCT c.interest_name FROM profile_interest_cards c
INNER JOIN users u ON u.id = c.user_id
WHERE u.email IN (
    'maya.chen@example.com',
    'daniel.ortiz@example.com',
    'priya.nair@example.com',
    'jordan.lee@example.com',
    'sam.rivera@example.com',
    'aiden.park@demo.example.com',
    'sofia.martinez@demo.example.com',
    'ethan.nguyen@demo.example.com',
    'olivia.patel@demo.example.com',
    'lucas.kim@demo.example.com',
    'emma.johnson@demo.example.com',
    'noah.garcia@demo.example.com',
    'ava.thompson@demo.example.com',
    'liam.tran@demo.example.com',
    'isabella.rossi@demo.example.com',
    'mateo.hernandez@demo.example.com',
    'mia.wong@demo.example.com',
    'elijah.brooks@demo.example.com',
    'harper.singh@demo.example.com',
    'james.okafor@demo.example.com',
    'amelia.lopez@demo.example.com',
    'benjamin.cho@demo.example.com',
    'charlotte.reyes@demo.example.com',
    'henry.adeyemi@demo.example.com',
    'evelyn.shah@demo.example.com',
    'alexander.lin@demo.example.com',
    'abigail.flores@demo.example.com',
    'daniel.kowalski@demo.example.com',
    'emily.ramirez@demo.example.com',
    'michael.huang@demo.example.com',
    'ella.fischer@demo.example.com',
    'sebastian.cruz@demo.example.com',
    'scarlett.mehta@demo.example.com',
    'jack.sullivan@demo.example.com',
    'grace.tanaka@demo.example.com',
    'owen.ibrahim@demo.example.com',
    'chloe.bennett@demo.example.com',
    'gabriel.silva@demo.example.com',
    'zoe.kaur@demo.example.com',
    'leo.petrov@demo.example.com',
    'lily.nakamura@demo.example.com',
    'ryan.castillo@demo.example.com',
    'hannah.osei@demo.example.com',
    'nathan.vu@demo.example.com',
    'aria.gupta@demo.example.com',
    'isaac.moreno@demo.example.com',
    'layla.haddad@demo.example.com',
    'caleb.wright@demo.example.com',
    'nora.jensen@demo.example.com',
    'adrian.le@demo.example.com',
    'maya.robinson@demo.example.com',
    'julian.ortega@demo.example.com',
    'ruby.chang@demo.example.com',
    'kai.mitchell@demo.example.com',
    'leah.abramov@demo.example.com'
);

DELETE pi FROM profile_interests pi
INNER JOIN users u ON u.id = pi.user_id
WHERE u.email IN (
    'maya.chen@example.com',
    'daniel.ortiz@example.com',
    'priya.nair@example.com',
    'jordan.lee@example.com',
    'sam.rivera@example.com',
    'aiden.park@demo.example.com',
    'sofia.martinez@demo.example.com',
    'ethan.nguyen@demo.example.com',
    'olivia.patel@demo.example.com',
    'lucas.kim@demo.example.com',
    'emma.johnson@demo.example.com',
    'noah.garcia@demo.example.com',
    'ava.thompson@demo.example.com',
    'liam.tran@demo.example.com',
    'isabella.rossi@demo.example.com',
    'mateo.hernandez@demo.example.com',
    'mia.wong@demo.example.com',
    'elijah.brooks@demo.example.com',
    'harper.singh@demo.example.com',
    'james.okafor@demo.example.com',
    'amelia.lopez@demo.example.com',
    'benjamin.cho@demo.example.com',
    'charlotte.reyes@demo.example.com',
    'henry.adeyemi@demo.example.com',
    'evelyn.shah@demo.example.com',
    'alexander.lin@demo.example.com',
    'abigail.flores@demo.example.com',
    'daniel.kowalski@demo.example.com',
    'emily.ramirez@demo.example.com',
    'michael.huang@demo.example.com',
    'ella.fischer@demo.example.com',
    'sebastian.cruz@demo.example.com',
    'scarlett.mehta@demo.example.com',
    'jack.sullivan@demo.example.com',
    'grace.tanaka@demo.example.com',
    'owen.ibrahim@demo.example.com',
    'chloe.bennett@demo.example.com',
    'gabriel.silva@demo.example.com',
    'zoe.kaur@demo.example.com',
    'leo.petrov@demo.example.com',
    'lily.nakamura@demo.example.com',
    'ryan.castillo@demo.example.com',
    'hannah.osei@demo.example.com',
    'nathan.vu@demo.example.com',
    'aria.gupta@demo.example.com',
    'isaac.moreno@demo.example.com',
    'layla.haddad@demo.example.com',
    'caleb.wright@demo.example.com',
    'nora.jensen@demo.example.com',
    'adrian.le@demo.example.com',
    'maya.robinson@demo.example.com',
    'julian.ortega@demo.example.com',
    'ruby.chang@demo.example.com',
    'kai.mitchell@demo.example.com',
    'leah.abramov@demo.example.com'
);

INSERT IGNORE INTO profile_interests (user_id, interest_id)
SELECT c.user_id, i.id FROM profile_interest_cards c
-- COLLATE avoids a mismatch when the two tables were created with different defaults.
INNER JOIN interests i ON i.name = c.interest_name COLLATE utf8mb4_unicode_ci
INNER JOIN users u ON u.id = c.user_id
WHERE u.email IN (
    'maya.chen@example.com',
    'daniel.ortiz@example.com',
    'priya.nair@example.com',
    'jordan.lee@example.com',
    'sam.rivera@example.com',
    'aiden.park@demo.example.com',
    'sofia.martinez@demo.example.com',
    'ethan.nguyen@demo.example.com',
    'olivia.patel@demo.example.com',
    'lucas.kim@demo.example.com',
    'emma.johnson@demo.example.com',
    'noah.garcia@demo.example.com',
    'ava.thompson@demo.example.com',
    'liam.tran@demo.example.com',
    'isabella.rossi@demo.example.com',
    'mateo.hernandez@demo.example.com',
    'mia.wong@demo.example.com',
    'elijah.brooks@demo.example.com',
    'harper.singh@demo.example.com',
    'james.okafor@demo.example.com',
    'amelia.lopez@demo.example.com',
    'benjamin.cho@demo.example.com',
    'charlotte.reyes@demo.example.com',
    'henry.adeyemi@demo.example.com',
    'evelyn.shah@demo.example.com',
    'alexander.lin@demo.example.com',
    'abigail.flores@demo.example.com',
    'daniel.kowalski@demo.example.com',
    'emily.ramirez@demo.example.com',
    'michael.huang@demo.example.com',
    'ella.fischer@demo.example.com',
    'sebastian.cruz@demo.example.com',
    'scarlett.mehta@demo.example.com',
    'jack.sullivan@demo.example.com',
    'grace.tanaka@demo.example.com',
    'owen.ibrahim@demo.example.com',
    'chloe.bennett@demo.example.com',
    'gabriel.silva@demo.example.com',
    'zoe.kaur@demo.example.com',
    'leo.petrov@demo.example.com',
    'lily.nakamura@demo.example.com',
    'ryan.castillo@demo.example.com',
    'hannah.osei@demo.example.com',
    'nathan.vu@demo.example.com',
    'aria.gupta@demo.example.com',
    'isaac.moreno@demo.example.com',
    'layla.haddad@demo.example.com',
    'caleb.wright@demo.example.com',
    'nora.jensen@demo.example.com',
    'adrian.le@demo.example.com',
    'maya.robinson@demo.example.com',
    'julian.ortega@demo.example.com',
    'ruby.chang@demo.example.com',
    'kai.mitchell@demo.example.com',
    'leah.abramov@demo.example.com'
);

COMMIT;
