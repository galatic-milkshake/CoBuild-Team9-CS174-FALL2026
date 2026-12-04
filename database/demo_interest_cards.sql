-- Real Interest Map cards with specific tags for the 5 seed accounts and 50 demo accounts.
-- Each card has a project-style title (like "Payments tool for student clubs"), the way
-- real members name theirs. Matching mostly uses the tags, which stay short and shared.
-- Tags overlap between people on purpose, so Discover shows shared-tag matches and
-- the "Tags with matches" suggestions have plenty to offer.
-- Each card copies the person's collaboration settings and offered/wanted skills.
-- Each card has its own mission and vision.
-- Run after seed.sql, seed_demo_users.sql and the interest-map and mission-vision migrations.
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
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Financial aid budgeting tool', 'Build a budgeting tool that tracks financial aid, rent and part-time income in one place.', 'Every student knows by week one whether their aid will last the semester.',
       '["fintech", "payments", "budgeting", "open banking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Money basics workshop for freshmen', 'Run a one-hour money basics workshop for incoming freshmen each fall.', 'A campus where no one signs their first loan without understanding it.',
       '["financial literacy", "edtech", "students"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Volunteer and nonprofit matching app', 'Design and launch an app that matches student volunteers with local nonprofits.', 'Small nonprofits never turn away help because they could not find it in time.',
       '["volunteering", "nonprofits", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Poster series for local nonprofits', 'Make a poster series that helps local nonprofits recruit volunteers.', 'Nonprofit events look as good as any brand on campus.',
       '["graphic design", "posters", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Beginner machine learning mentoring', 'Mentor beginners through small machine learning projects with real data.', 'First-years who think ML is not for them ship their first model by spring.',
       '["ai", "machine learning", "data science", "mentoring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Data analysis bootcamp for first-years', 'Run a four-week data analysis bootcamp for first-year students.', 'Data skills become something every major picks up, not just CS.',
       '["mentoring", "first-gen students", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Low-carbon commute rewards app', 'Prototype an app that rewards students for biking, walking or taking transit.', 'Low-carbon commuting becomes the default on campus.',
       '["climate tech", "sustainability", "energy", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus green commute challenge', 'Launch a month-long green commute challenge between dorms.', 'An annual campus tradition that cuts commuting emissions every year.',
       '["community", "campus programs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Unity mobile game side project', 'Finish a small Unity game for phones and publish it on the app store.', 'Build up a portfolio that gets me into a game studio internship.',
       '["game dev", "mobile apps", "unity"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Mobile dev and algorithms study group', 'Meet weekly to work through mobile development and algorithms coursework.', 'A study group that keeps going long after this semester.',
       '["study group", "mobile apps", "learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI quiz maker from lecture slides', 'Build an AI study buddy that turns lecture slides into short practice quizzes.', 'Studying feels like a two-minute game, not a chore.',
       '["ai", "machine learning", "edtech", "study tools"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Practice quiz library for intro courses', 'Write a shared library of practice quizzes for the biggest intro courses.', 'No student fails an intro course for lack of practice material.',
       '["edtech", "quizzes", "study tools"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Youth soccer coaching volunteer', 'Coach a weekend youth soccer team at the community center.', 'Run a free soccer program that any kid in the neighborhood can join.',
       '["soccer", "coaching"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Telehealth check-in for campus clinics', 'Launch a simple telehealth check-in page for campus clinics.', 'Students get care without waiting days for an appointment.',
       '["telehealth", "clinics", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Shopify store for thrifted fashion', 'Open a Shopify store for thrifted and upcycled clothing.', 'Second-hand fashion becomes the first place students shop.',
       '["shopify", "sustainable fashion", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sustainable fashion swap events', 'Host a clothing swap every month with student clubs.', 'Every campus runs swaps instead of sending clothes to landfill.',
       '["sustainability", "sustainable fashion"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Syllabus to AI study plan tool', 'Co-found a tool that turns a course syllabus into a weekly AI study plan.', 'Every student starts the semester with a plan that adapts as they go.',
       '["ai", "machine learning", "edtech", "product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ethan.nguyen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Weekly study planner research', 'Interview students about how they plan their study week.', 'Design study tools from real habits, not guesses.',
       '["edtech", "study planning", "ux research"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ethan.nguyen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Dorm energy competition app', 'Build an app that shows each dorm its energy use and turns savings into a competition.', 'Dorms compete to save energy every semester, with real savings on the bill.',
       '["sustainability", "energy", "mobile apps", "campus"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Student wellness app launch', 'Launch a wellness app with campus mental health resources in one place.', 'Students find the right kind of help on their first try.',
       '["health apps", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source contributor community', 'Grow our open-source project from five contributors to twenty-five.', 'A welcoming project where first-time contributors become maintainers.',
       '["open source", "community growth"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Payments tool for student clubs', 'Build a lightweight payments and payout tool so student clubs can sell online in an afternoon.', 'Every student club runs its finances as smoothly as a small business.',
       '["fintech", "payments", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lucas.kim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Pop-up shop merch checkout', 'Add a simple checkout for pop-up merch sales.', 'Student makers sell at any event without cash or awkward transfers.',
       '["e-commerce", "payments", "merch", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lucas.kim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Personal workout plan designs', 'Design personal workout plans that feel made for each person.', 'Fitness apps that feel like a coach, not a spreadsheet.',
       '["fitness", "workouts", "branding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI workout and gear recommender', 'Build an AI recommender that suggests workouts and the gear to match.', 'A personal trainer in every student''s pocket.',
       '["ai", "recommendations"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Branding for online boutiques', 'Create brand kits for small online boutiques.', 'Small shops look as polished as big brands from day one.',
       '["online boutiques", "branding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Food bank volunteer scheduler', 'Build a scheduler that fills food bank volunteer shifts automatically.', 'No food bank shift goes empty.',
       '["volunteering", "nonprofits", "food bank", "accessibility"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Service trip planner', 'Build a planner that helps students find and plan service trips.', 'Service trips are affordable and easy to organize for every club.',
       '["service trips", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Accessible browser games', 'Make simple browser games that work with screen readers and keyboards.', 'Accessible games are the norm, not an afterthought.',
       '["web games", "accessibility"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Plain-language course reading summaries', 'Rewrite dense course readings into plain-language summaries for first-gen students.', 'Course material is never the barrier between a student and a degree.',
       '["education", "edtech", "learning", "plain language"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'First-gen student peer network', 'Start a peer network that pairs first-gen students with upperclassmen.', 'Every first-gen student has someone who has been there.',
       '["first-gen students", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Student budgeting API', 'Build a budgeting API that categorizes student bank exports.', 'Budgeting apps for students can be built in a weekend.',
       '["fintech", "budgeting", "personal finance", "apis"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'liam.tran@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI expense categorizer', 'Train an AI model that sorts student expenses into clear categories.', 'Students see exactly where their money goes without manual tracking.',
       '["machine learning", "expense tracking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'liam.tran@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Marketplace for student-run shops', 'Co-found a marketplace for student-run shops.', 'Student entrepreneurs have one trusted place to sell on campus.',
       '["marketplace", "small business", "instagram shops", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Mutual-aid fundraising drive', 'Run a fundraising drive for campus mutual-aid groups.', 'Mutual aid on campus is always funded when students need it.',
       '["mutual aid", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Shop payments that fund mutual aid', 'Route a share of every marketplace sale to mutual aid.', 'Shopping on campus supports the community by default.',
       '["payments"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate data visualization app', 'Turn campus climate data into clear, interactive charts.', 'Anyone can understand local climate data at a glance.',
       '["climate data", "data visualization", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mateo.hernandez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Interactive climate art installation', 'Build an interactive climate art installation with a companion app.', 'Art that makes climate data impossible to ignore.',
       '["installations", "graphic design", "posters"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mateo.hernandez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Computer vision form coach', 'Build a computer vision coach that gives feedback on form.', 'Anyone can get expert feedback on their form without a coach.',
       '["ai", "machine learning", "computer vision"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Dance pose feedback app', 'Build an app that scores dance poses against a reference video.', 'Dancers practice with instant feedback anywhere.',
       '["pose detection", "dance", "fitness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Women in tech mentoring circle', 'Run a mentoring circle for women starting out in tech.', 'More women stay in tech majors past the first year.',
       '["mentoring", "women in tech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Medication reminders for athletes', 'Build a medication and recovery reminder app for student athletes.', 'Athletes never miss a dose or a recovery session.',
       '["health apps", "medication reminders", "athletes"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Recovery tracker for track athletes', 'Track sleep, soreness and training load for track athletes.', 'Coaches see injury risk before it becomes an injury.',
       '["track", "recovery", "athletes"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI meal suggestions for athletes', 'Suggest meals that match each athlete''s training day.', 'Good nutrition is easy for athletes on a student budget.',
       '["ai", "nutrition"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI party game for game jams', 'Co-found a party game that uses AI to generate new rounds every time.', 'A party game that never gets old.',
       '["party games", "game jams", "product management"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'harper.singh@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Generative AI round builder', 'Build the generator that writes fresh AI party game rounds.', 'Game rounds that feel handmade, every time.',
       '["ai", "generative ai"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'harper.singh@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Health insurance explainer', 'Explain health insurance and clinic options to students in plain language.', 'No student skips care because insurance is confusing.',
       '["health literacy", "insurance", "clinics", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Plain-language tutoring guides', 'Write plain-language tutoring guides for hard intro topics.', 'Every tutor has clear guides ready for any student.',
       '["plain language", "tutoring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Product copy for small shops', 'Write product descriptions for small online shops.', 'Small shops sell more with words that sound like them.',
       '["content writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Study abroad group trip planner', 'Build a planner for study abroad group trips.', 'Group trips are planned in one place, not twenty chats.',
       '["study abroad", "group trips", "budgeting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'amelia.lopez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Split-the-bill trip budgeting app', 'Build an app that splits trip costs automatically.', 'Friends never argue about money after a trip again.',
       '["budgeting", "split costs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'amelia.lopez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Browser game with AI art', 'Make a browser game with AI-generated art.', 'Small teams can ship games that look big.',
       '["browser games", "game dev", "ai art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'In-game store prototype', 'Prototype an AI-powered in-game store.', 'In-game stores that recommend items players actually want.',
       '["online store", "frontend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Generative AI art pipeline', 'Build a pipeline that turns sketches into game-ready AI art.', 'Artists keep creative control while AI handles the busywork.',
       '["generative ai", "ai art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sales insights for small online shops', 'Co-found a sales-insights tool for small online shops.', 'Every small shop can understand its data without a data team.',
       '["sales data", "analytics", "small business"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'charlotte.reyes@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'SQL dashboards for finance data', 'Build SQL dashboards that track student finance trends.', 'Finance teams make decisions from live data, not old spreadsheets.',
       '["data", "sql", "dashboards"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'charlotte.reyes@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source course planner', 'Grow an open-source course-planning tool with student contributors.', 'Every student can plan their degree in minutes.',
       '["open source", "user research", "roadmaps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'henry.adeyemi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Course planning user research', 'Interview students about how they choose their courses.', 'Course planning tools built around how students really decide.',
       '["course planning", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'henry.adeyemi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fast storefront for sustainable fashion', 'Speed up storefronts for sustainable fashion brands.', 'Sustainable shops load faster than fast fashion.',
       '["sustainable fashion", "storefronts", "web performance"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'evelyn.shah@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Carbon footprint labels for online stores', 'Add a carbon-footprint label to online store products.', 'Shoppers see the carbon cost of every order before they buy.',
       '["carbon footprint", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'evelyn.shah@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'DJ sets for campus live events', 'Play DJ sets at campus events and student parties.', 'A student-run events crew that books every big campus night.',
       '["dj", "live events", "live music"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Charity 5K run with live music', 'Organize a charity 5K run with live music along the route.', 'A yearly charity run that the whole city joins.',
       '["fitness", "running", "charity 5k"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Workout music for wellness', 'Co-found a fitness app that syncs workouts with music tempo.', 'Workouts that feel as good as a favorite playlist.',
       '["wellness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Textbook resale marketplace', 'Turn the textbook resale page into a real marketplace.', 'No student pays full price for a used textbook.',
       '["marketplace", "textbooks", "resale", "marketing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'abigail.flores@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Cheaper textbooks for every class', 'Collect and share cheaper textbook options for every class.', 'Every course has an affordable textbook option.',
       '["textbooks", "students"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'abigail.flores@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source symptom checker redesign', 'Improve the interface of an open-source symptom checker.', 'Free health tools as easy to use as paid ones.',
       '["open source", "healthcare", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Patient intake form redesign', 'Redesign patient intake forms to be shorter and clearer.', 'Patients finish intake in two minutes on their phone.',
       '["symptom checker", "patient intake"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI triage for the symptom checker', 'Add AI triage suggestions to the symptom checker.', 'People know quickly whether to rest, call or go in.',
       '["ai", "healthcare"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Credit-building payments app', 'Co-found a payments app that helps first-gen students build credit safely.', 'Every student graduates with a credit score, not credit debt.',
       '["fintech", "payments", "financial inclusion", "credit building"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Medical bill payment plans', 'Build payment plans that make medical bills manageable.', 'No student drops out over a medical bill.',
       '["medical bills", "financial inclusion"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Live music nights on campus', 'Host live music nights featuring student bands.', 'A regular stage where every student musician gets heard.',
       '["live music"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Donation forecasting for nonprofits', 'Build a dashboard that forecasts donations for local nonprofits.', 'Nonprofits plan with confidence instead of guessing.',
       '["nonprofits", "data science", "forecasting", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'michael.huang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel safety data map', 'Map travel safety data for student travelers.', 'Students travel with the same safety info as locals.',
       '["travel safety", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'michael.huang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Design-first student payments app', 'Co-found a student payments app with a design-first approach.', 'Money apps that students actually enjoy opening.',
       '["fintech", "payments", "product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Financial literacy mobile app', 'Build a mobile app that teaches financial literacy in five-minute lessons.', 'Financial literacy becomes a habit, not a class.',
       '["financial literacy", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Product design portfolio sprint', 'Spend four weeks building a product design portfolio.', 'Land a product design internship next summer.',
       '["product design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Setlist app for student bands', 'Grow the setlist app for student bands.', 'Every student band runs its shows from one app.',
       '["guitar", "live music", "setlists", "bands"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source tools for musicians', 'Build open-source tools that help musicians organize rehearsals.', 'Free tools that make music collaboration easy.',
       '["open source", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Tour planner for student bands', 'Turn the setlist app into a tour-planning tool for student bands.', 'Student bands tour as easily as they play local gigs.',
       '["tour planning", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Game servers for indie games', 'Run reliable game servers for indie multiplayer games.', 'Indie teams launch multiplayer games without a backend team.',
       '["indie games", "game dev", "game servers"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source game backend', 'Build an open-source backend for small game studios.', 'A shared backend every indie studio can rely on.',
       '["open source", "backend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Storefront for indie game devs', 'Co-found an open-source storefront for indie game developers.', 'Indie developers keep more of every sale.',
       '["storefront", "indie games"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus air quality and energy forecasts', 'Forecast campus air quality and energy demand with ML.', 'The campus cuts energy use without losing comfort.',
       '["climate tech", "air quality", "energy", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source energy demand model', 'Co-found an open-source tool that predicts campus energy demand.', 'Any campus can forecast its energy use for free.',
       '["open source", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI geography travel game', 'Build an AI travel game that teaches geography.', 'Students learn geography by exploring the world in a game.',
       '["game ai", "educational games"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Game recommendation engine', 'Build a recommendation engine that suggests games players will love.', 'Players find their next favorite game in seconds.',
       '["machine learning", "recommendations"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Geography quizzes for travelers', 'Create geography quizzes for travelers.', 'Travelers arrive knowing the place they visit.',
       '["geography", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Youth basketball fundraiser', 'Organize a fundraiser for the youth basketball league.', 'Every kid in the league plays with good gear.',
       '["basketball", "youth sports", "fundraising"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Team dues and fundraising app', 'Co-found an app that handles dues and fundraising for community sports teams.', 'Community teams spend time playing, not chasing payments.',
       '["payments", "fundraising"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Free youth sports clinics', 'Run free weekend sports clinics for kids.', 'Youth sports open to every family, whatever their budget.',
       '["youth sports", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel gear review site', 'Build a travel-gear review site.', 'Honest reviews that save students money on gear.',
       '["travel guides", "reviews", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Indie game review column', 'Write a monthly indie game review column.', 'Help great indie games find the players they deserve.',
       '["game reviews", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Product review copywriting', 'Write product reviews and copy for small shops.', 'Shoppers trust small shops because of honest copy.',
       '["product reviews", "copywriting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Language learning mobile game', 'Co-found a mobile game that teaches languages through travel stories.', 'Learning a language feels like playing a game.',
       '["educational games", "mobile apps", "game dev"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Language learning through stories', 'Teach language through short interactive stories.', 'Language learning that feels like reading a good book.',
       '["language learning", "edtech"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Travel phrasebook app', 'Build a phrasebook app for student travelers.', 'Students handle any trip abroad with confidence.',
       '["language learning", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Next release of our open-source party game', 'Find backend and mobile developers to ship the next version of our open-source party game.', 'A party game anyone can play, mod and share.',
       '["party games", "game dev", "product management"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'zoe.kaur@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source game community', 'Grow a community around our open-source game.', 'A game whose players are its developers.',
       '["open source", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'zoe.kaur@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Personal training program builder', 'Build a tool that creates personal training programs.', 'Personal training is affordable for every student.',
       '["personal training", "fitness", "coaching"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leo.petrov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI personal trainer app', 'Co-found an AI personal-training app.', 'An AI trainer that adapts to each body.',
       '["ai", "fitness", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leo.petrov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Teacher dashboard for struggling topics', 'Co-found an edtech dashboard that shows teachers which topics students struggle with.', 'Teachers fix gaps before the exam, not after.',
       '["education", "edtech", "learning", "dashboards"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lily.nakamura@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Learning analytics with AI', 'Analyze learning data with AI to find what helps students learn.', 'Teaching decisions backed by real learning data.',
       '["ai", "learning analytics", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lily.nakamura@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Clinic appointment scheduler', 'Build a secure appointment scheduler for clinics.', 'Students book clinic visits as easily as booking a table.',
       '["clinics", "scheduling", "apis", "telehealth"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ryan.castillo@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Tutoring session scheduler', 'Build a tutoring session scheduler for the learning center.', 'No student waits a week for tutoring help.',
       '["tutoring", "scheduling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ryan.castillo@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Esports tournament hackathon', 'Run an esports tournament hackathon over one weekend.', 'A yearly hackathon that builds tools for the esports scene.',
       '["esports", "tournaments", "hackathon"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source tournament brackets', 'Co-found an open-source esports tournament bracket tool.', 'Every school club runs tournaments for free.',
       '["open source", "tournaments"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus esports league', 'Start a campus esports league.', 'Esports as recognized on campus as any varsity sport.',
       '["esports", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Crowdfunding for student music festivals', 'Build a crowdfunding page for student music festivals.', 'Student festivals funded by the community they serve.',
       '["music production", "festivals", "crowdfunding"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nathan.vu@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source music production tools', 'Fund and grow open-source music production tools.', 'Music production tools free for every student.',
       '["open source", "crowdfunding", "music production"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nathan.vu@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Pharmacy demand forecasting', 'Mentor students and build an AI tool that helps small pharmacies forecast demand.', 'Small pharmacies never run out of essential medicine.',
       '["pharmacy", "machine learning", "forecasting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aria.gupta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Online pharmacy inventory planner', 'Plan inventory for small online pharmacies.', 'Online pharmacies stock the right medicine at the right time.',
       '["online pharmacy", "demand forecasting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aria.gupta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Green shipping recommendations', 'Build a green-shipping recommendation tool.', 'Online stores pick the greenest shipping option by default.',
       '["carbon footprint", "shipping", "sustainability", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isaac.moreno@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Shipping cost and emissions data', 'Analyze shipping costs and emissions for online stores.', 'Stores see the true cost of every delivery.',
       '["shipping", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isaac.moreno@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Matchmaking backend for multiplayer games', 'Build a matchmaking backend for multiplayer games.', 'Fair, fast matches in every indie multiplayer game.',
       '["matchmaking", "game dev", "backend"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI-powered travel adventure game', 'Co-found an AI-powered travel adventure game.', 'Players explore real places through a story they shape.',
       '["travel games", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Game AI opponents', 'Build AI opponents that feel human.', 'Game AI that plays like a friend, not a script.',
       '["ai", "game ai"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Budget travel map', 'Design a map that helps students find budget travel spots.', 'Students travel more for less.',
       '["budget travel", "maps", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source trip planner', 'Design an open-source trip planner.', 'A free trip planner that anyone can improve.',
       '["open source", "maps", "ux design"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AI trip itinerary builder', 'Build an AI tool that creates trip itineraries.', 'Travel planning in minutes instead of hours.',
       '["ai", "trip planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Illustration and drawing lessons', 'Teach illustration and drawing lessons.', 'Anyone who wants to draw can learn for free.',
       '["drawing", "illustration", "art lessons"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Open-source art tutorials', 'Write open-source art tutorials.', 'A free art school anyone can contribute to.',
       '["open source", "tutorials"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Free online art lessons', 'Build an open-source art-lesson platform.', 'Art lessons free for every student.',
       '["art lessons", "tutorials"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Volunteer musician booking platform', 'Build a booking platform for volunteer musicians.', 'Every community event has live music.',
       '["live music", "festivals", "events"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Benefit concerts for nonprofits', 'Organize benefit concerts for local nonprofits.', 'Music raises money for causes year-round.',
       '["nonprofits", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Student band touring', 'Plan a summer tour for a student band.', 'Student bands tour the region every summer.',
       '["touring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate data dashboard for nonprofits', 'Build a climate data dashboard for nonprofits.', 'Nonprofits use climate data to win grants.',
       '["climate data", "dashboards", "nonprofits"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus orchestra outreach', 'Bring the campus orchestra to local schools.', 'Every child hears live classical music.',
       '["violin", "orchestra"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Climate talks for campus groups', 'Present climate data to campus groups.', 'Every campus group understands its climate impact.',
       '["nonprofits", "public speaking"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       2
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Health education app for teens', 'Co-found a health-education app for teens.', 'Teens get trustworthy health answers.',
       '["health education", "teens", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'julian.ortega@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Health class tutoring', 'Tutor students in health classes.', 'Health classes that every student passes.',
       '["tutoring", "health education"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'julian.ortega@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Marathon training planner', 'Build a marathon training planner that adapts to travel schedules.', 'Runners train anywhere without losing progress.',
       '["running", "marathon", "training plans", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ruby.chang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Running routes for trips', 'Map running routes for traveling runners.', 'Runners find a safe route in any city.',
       '["running routes", "travel planning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ruby.chang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Round-up investing startup', 'Co-found a round-up investing startup.', 'Students start investing with spare change.',
       '["fintech", "data", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'kai.mitchell@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Round-ups for climate projects', 'Co-found a fintech app that rounds up purchases into climate projects.', 'Everyday spending funds climate projects.',
       '["climate tech", "green investing", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'kai.mitchell@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fair-lending calculator for students', 'Build a fair-lending calculator for students.', 'Students compare loans fairly before signing.',
       '["fintech", "payments", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       0
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leah.abramov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Budgeting workshops for students', 'Teach budgeting workshops for students.', 'Every student leaves with a budget that works.',
       '["financial literacy", "budgeting", "volunteering"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       1
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leah.abramov@demo.example.com';

-- ---------------------------------------------------------------------------
-- More varied interests, so keyword searches (robotics, film, cybersecurity,
-- cooking, space ...) find people. Most topics are shared by two people.
-- ---------------------------------------------------------------------------

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Club website builder', 'Build a drag-and-drop website builder that any student club can use in an hour.', 'Every club on campus has a site that is easy to keep up to date.',
       '["web development", "react", "clubs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Deploy your first app workshop', 'Teach a hands-on workshop where students put their first app on the cloud.', 'No student project stays stuck on a laptop.',
       '["cloud", "devops", "aws", "workshops"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.chen@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Accessibility audit of campus sites', 'Review campus websites with screen readers and fix the worst problems.', 'Every campus page works for every student.',
       '["accessibility", "ux design", "web development"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Pet adoption matcher', 'Design an app that matches students with shelter pets that fit their schedule.', 'More shelter pets go home with people ready for them.',
       '["animals", "nonprofits", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.ortiz@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Sleep habits study', 'Run a small study on how students'' sleep changes during exam weeks.', 'Campus schedules that respect how students actually sleep.',
       '["psychology", "research", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Math olympiad study group', 'Meet weekly to practice competition math problems together.', 'A campus team that places at regional math competitions.',
       '["math", "competitions", "study group"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'priya.nair@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'EV charging finder', 'Map every electric vehicle charger near campus with live availability.', 'Driving electric is easy for every student and staff member.',
       '["electric vehicles", "maps", "energy"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Bike lane mapping project', 'Map safe bike routes around campus and share them with the city.', 'A connected network of safe bike lanes around every school.',
       '["urban planning", "maps", "cycling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jordan.lee@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Pomodoro study app', 'Build a focus timer app with study streaks and shared study rooms.', 'Studying with friends online feels like being in the library together.',
       '["productivity", "study tools", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Chess club tournament app', 'Run chess club tournaments with automatic pairings and ratings.', 'Every chess club runs fair tournaments with no paperwork.',
       '["chess", "tournaments", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sam.rivera@example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Calculus practice bot', 'Build an AI tutor that gives step-by-step hints for calculus problems.', 'No student gives up on calculus for lack of help at midnight.',
       '["math", "tutoring", "ai"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aiden.park@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Fashion design portfolio', 'Design and sew a small capsule collection for my portfolio.', 'A sustainable clothing label started from campus.',
       '["fashion", "design", "sewing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sofia.martinez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'VR campus tour', 'Build a virtual reality tour so new students can explore campus from home.', 'Every prospective student can visit campus, wherever they live.',
       '["vr", "3d", "campus"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ethan.nguyen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus garden sensor network', 'Put soil and water sensors in the campus garden and show the data on a dashboard.', 'Gardens that water themselves only when plants need it.',
       '["gardening", "iot", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'olivia.patel@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Portrait photography for LinkedIn', 'Offer free professional headshots to students before career fairs.', 'Every student has a profile photo that opens doors.',
       '["photography", "branding", "careers"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emma.johnson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Phishing awareness game', 'Make a short browser game that teaches students to spot phishing emails.', 'Students recognise scams before they click.',
       '["cybersecurity", "security", "web games"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'noah.garcia@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Student newspaper website', 'Rebuild the student newspaper website so stories are easy to publish and read.', 'An independent student press that reaches every student.',
       '["journalism", "writing", "web development"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus history podcast', 'Record a podcast about the stories behind campus buildings and traditions.', 'Every student knows the history of the place they study.',
       '["podcast", "history", "storytelling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ava.thompson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus Wi-Fi security audit', 'Test the campus guest Wi-Fi for common weaknesses and report them safely.', 'A campus network students can trust with their data.',
       '["cybersecurity", "networking", "security"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'liam.tran@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Instagram growth for clubs', 'Run a social media playbook that helps student clubs grow their following.', 'Every club fills its events through its own social media.',
       '["marketing", "social media", "clubs"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isabella.rossi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Tiny house design', 'Design an affordable, energy-efficient tiny house for student housing.', 'Low-cost, green housing options near every campus.',
       '["architecture", "design", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mateo.hernandez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Robot arm that sorts recycling', 'Build a robot arm that uses computer vision to sort recycling.', 'Recycling that sorts itself on every campus.',
       '["robotics", "computer vision", "sustainability"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'mia.wong@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'AR anatomy flashcards', 'Build augmented reality flashcards that show 3D anatomy on your desk.', 'Anatomy you can walk around instead of memorising from a page.',
       '["ar", "medicine", "study tools"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'elijah.brooks@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Model UN prep tool', 'Build a tool that helps delegates research countries and draft resolutions.', 'Every Model UN delegate arrives prepared.',
       '["policy", "debate", "international relations"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'harper.singh@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Tenant rights explainer', 'Write a plain-language guide to student tenant rights and leases.', 'No student signs a lease they do not understand.',
       '["law", "housing", "writing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Poetry zine', 'Publish a quarterly zine of student poetry and art.', 'A lasting home for student writers on campus.',
       '["writing", "poetry", "publishing"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'james.okafor@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Budget recipe app for dorms', 'Build an app of cheap recipes that work with a microwave and a mini fridge.', 'Students eat well on a student budget.',
       '["cooking", "food", "budgeting"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'amelia.lopez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, '2D animated short', 'Animate a three-minute short film with a small student crew.', 'A student film that plays at a real festival.',
       '["animation", "illustration", "storytelling", "film"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'benjamin.cho@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Basketball stats dashboard', 'Build a stats dashboard for the campus basketball team.', 'Every campus team uses data to train smarter.',
       '["sports analytics", "data", "basketball"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'charlotte.reyes@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Internship tracker', 'Build a tracker for internship applications, deadlines and interviews.', 'No student misses an internship deadline.',
       '["careers", "internships", "productivity"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'henry.adeyemi@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus food waste tracker', 'Measure dining hall food waste and share the numbers each week.', 'Dining halls that cook only what students eat.',
       '["food", "sustainability", "data"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'evelyn.shah@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Founder stories podcast', 'Interview student founders about their first year of building.', 'Every student hears that starting something is possible.',
       '["podcast", "audio", "startups"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'alexander.lin@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Resume review platform', 'Match students with alumni who review resumes for free.', 'Every student applies with a resume someone has checked.',
       '["careers", "resumes", "mentoring"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'abigail.flores@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, '3D-printed prosthetic hand', 'Design a low-cost 3D-printed prosthetic hand with an open design.', 'Affordable prosthetics anyone with a 3D printer can make.',
       '["3d printing", "hardware", "healthcare"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'daniel.kowalski@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Crypto literacy workshops', 'Teach students how crypto works and how to avoid common scams.', 'Students make informed choices about digital money.',
       '["blockchain", "crypto", "financial literacy"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'emily.ramirez@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Plant disease detector', 'Train a model that spots plant diseases from phone photos.', 'Small farmers catch crop disease early.',
       '["biology", "agriculture", "machine learning"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'michael.huang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Study tips YouTube channel', 'Make short videos with study tips from real students.', 'A channel that helps every new student find their study rhythm.',
       '["video", "content creation", "youtube"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ella.fischer@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Game soundtrack composing', 'Compose original music for student-made games.', 'Every indie game has music made for it.',
       '["music composition", "game dev", "audio"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'sebastian.cruz@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Ticket resale on blockchain', 'Build a fair ticket resale system for campus events on a blockchain.', 'No more scalped tickets for student events.',
       '["blockchain", "web3", "events"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'scarlett.mehta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'CubeSat team', 'Join a student team building a small satellite for a launch program.', 'A satellite built by students in orbit.',
       '["space", "aerospace", "physics"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Smart dorm room sensors', 'Build low-cost sensors that track dorm temperature and energy use.', 'Dorms that save energy without anyone noticing.',
       '["iot", "hardware", "energy"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       6
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'jack.sullivan@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Stargazing night planner', 'Plan monthly stargazing nights with telescopes and sky maps.', 'Every student sees Saturn''s rings at least once.',
       '["astronomy", "space", "events"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'grace.tanaka@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Line-following robot for the robotics club', 'Build a line-following robot for the robotics club''s first competition.', 'A robotics club that welcomes total beginners.',
       '["robotics", "arduino", "hardware"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'owen.ibrahim@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Student short film', 'Write and shoot a ten-minute short film with a student crew.', 'Student films that get seen beyond campus.',
       '["film", "video editing", "storytelling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'chloe.bennett@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Language exchange matching', 'Pair students who want to practise each other''s languages.', 'Every student has a conversation partner in the language they are learning.',
       '["language learning", "culture", "community"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'gabriel.silva@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Maker space booking app', 'Build a booking app for the maker space''s 3D printers and laser cutters.', 'The maker space is always busy and never double-booked.',
       '["3d printing", "maker space", "scheduling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'zoe.kaur@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Peer support chat', 'Build an anonymous peer support chat staffed by trained students.', 'No student feels alone during a hard week.',
       '["mental health", "psychology", "wellness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'leo.petrov@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Chemistry homework helper', 'Build a step-by-step helper for general chemistry problems.', 'Chemistry stops being the class students fear most.',
       '["chemistry", "tutoring", "stem"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'lily.nakamura@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Nursing shift swap app', 'Build an app that lets nursing students swap clinical shifts safely.', 'Nursing students balance clinicals and classes without stress.',
       '["nursing", "healthcare", "scheduling"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ryan.castillo@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Drone mapping of campus', 'Fly drones to make an up-to-date 3D map of campus.', 'Accurate campus maps that update every semester.',
       '["drones", "maps", "photography"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'hannah.osei@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Urban farming co-op', 'Start a student co-op that grows vegetables on rooftops.', 'Fresh food grown within walking distance of every dorm.',
       '["agriculture", "community", "food"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nathan.vu@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Lab protocol sharing app', 'Build an app where research labs share and comment on protocols.', 'Lab knowledge that does not disappear when students graduate.',
       '["biology", "biotech", "research"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'aria.gupta@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'E-scooter safety data', 'Analyse e-scooter crash data around campus to find dangerous spots.', 'Safer streets for everyone riding to class.',
       '["electric vehicles", "data", "safety"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'isaac.moreno@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus escape room game', 'Build an augmented reality escape room that runs across campus.', 'Orientation week that new students remember.',
       '["ar", "game dev", "puzzles"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'layla.haddad@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Campus photo walk club', 'Lead monthly photo walks that explore hidden corners of campus.', 'A shared photo archive of campus life.',
       '["photography", "community", "art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'caleb.wright@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Theater set design', 'Design and build sets for the spring student play.', 'Student theatre that looks as good as the professionals.',
       '["theater", "design", "art"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'nora.jensen@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Digital museum archive', 'Digitise the university museum''s collection for the web.', 'Anyone can explore the museum from anywhere.',
       '["history", "archives", "web development"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'adrian.le@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Dance team practice videos', 'Film and share practice videos for the campus dance team.', 'Dancers can practise any routine at home.',
       '["dance", "video", "fitness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'maya.robinson@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Pet first-aid guide app', 'Build a pet first-aid guide app with vets as reviewers.', 'Every pet owner knows what to do in an emergency.',
       '["animals", "healthcare", "mobile apps"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'julian.ortega@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Cycling club route planner', 'Plan weekly group rides with routes for every level.', 'A cycling club where nobody gets left behind.',
       '["cycling", "maps", "fitness"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'ruby.chang@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Stock market simulation game', 'Build a stock market game that teaches investing with fake money.', 'Students learn to invest before risking real money.',
       '["investing", "finance", "game dev"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
FROM profiles p INNER JOIN users u ON u.id = p.user_id
WHERE u.email = 'kai.mitchell@demo.example.com';

INSERT INTO profile_interest_cards (
    user_id, interest_name, mission, vision, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills, wanted_skills, sort_order
)
SELECT p.user_id, 'Debate club practice timer', 'Build a practice timer and judging app for the debate club.', 'Every debate practice runs like a real tournament.',
       '["debate", "public speaking", "web development"]',
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode, p.working_preferences,
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'offered'), JSON_ARRAY()),
       COALESCE((SELECT JSON_ARRAYAGG(ps.skill_id) FROM profile_skills ps
                 WHERE ps.user_id = p.user_id AND ps.skill_type = 'wanted'), JSON_ARRAY()),
       5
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
