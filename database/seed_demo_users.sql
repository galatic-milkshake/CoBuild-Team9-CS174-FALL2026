-- 50 fictional demo users for testing discovery, filters and pagination.
-- Run after schema.sql (and seed.sql if you want its five accounts too).
-- INSERT IGNORE keeps this file safe to run more than once.
--
-- Every account uses an @demo.example.com email, so they are easy to find and remove:
--   database/remove_demo_users.sql
-- Password for every demo account: CoBuild-demo-2026
-- Generated file. Do not use these accounts on a public launch.

-- ---------------------------------------------------------------------------
-- Users (created between 1 and 60 days ago, so lists have a realistic order)
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO users (email, password_hash, created_at) VALUES
    ('aiden.park@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 47 DAY),
    ('sofia.martinez@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 43 DAY),
    ('ethan.nguyen@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 36 DAY),
    ('olivia.patel@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 39 DAY),
    ('lucas.kim@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 54 DAY),
    ('emma.johnson@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 24 DAY),
    ('noah.garcia@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 24 DAY),
    ('ava.thompson@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 26 DAY),
    ('liam.tran@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 34 DAY),
    ('isabella.rossi@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 15 DAY),
    ('mateo.hernandez@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 27 DAY),
    ('mia.wong@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 36 DAY),
    ('elijah.brooks@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 50 DAY),
    ('harper.singh@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 17 DAY),
    ('james.okafor@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 3 DAY),
    ('amelia.lopez@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 28 DAY),
    ('benjamin.cho@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 37 DAY),
    ('charlotte.reyes@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 57 DAY),
    ('henry.adeyemi@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 55 DAY),
    ('evelyn.shah@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 42 DAY),
    ('alexander.lin@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 11 DAY),
    ('abigail.flores@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 29 DAY),
    ('daniel.kowalski@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 26 DAY),
    ('emily.ramirez@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 47 DAY),
    ('michael.huang@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 2 DAY),
    ('ella.fischer@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 20 DAY),
    ('sebastian.cruz@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 49 DAY),
    ('scarlett.mehta@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 26 DAY),
    ('jack.sullivan@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 47 DAY),
    ('grace.tanaka@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 43 DAY),
    ('owen.ibrahim@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 1 DAY),
    ('chloe.bennett@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 59 DAY),
    ('gabriel.silva@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 29 DAY),
    ('zoe.kaur@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 42 DAY),
    ('leo.petrov@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 6 DAY),
    ('lily.nakamura@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 12 DAY),
    ('ryan.castillo@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 16 DAY),
    ('hannah.osei@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 48 DAY),
    ('nathan.vu@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 29 DAY),
    ('aria.gupta@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 29 DAY),
    ('isaac.moreno@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 27 DAY),
    ('layla.haddad@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 18 DAY),
    ('caleb.wright@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 5 DAY),
    ('nora.jensen@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 9 DAY),
    ('adrian.le@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 53 DAY),
    ('maya.robinson@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 46 DAY),
    ('julian.ortega@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 36 DAY),
    ('ruby.chang@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 37 DAY),
    ('kai.mitchell@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 6 DAY),
    ('leah.abramov@demo.example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u', NOW() - INTERVAL 58 DAY);

-- ---------------------------------------------------------------------------
-- Profiles
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO profiles (
    user_id, display_name, headline, background, mission, vision,
    collaboration_type, time_commitment, availability, work_mode,
    working_preferences, campus, city, contact_email, contact_link,
    contact_visibility, created_at, updated_at
)
SELECT u.id, p.display_name, p.headline, p.background, p.mission, p.vision,
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode,
       p.working_preferences, p.campus, p.city, p.contact_email, p.contact_link,
       p.contact_visibility, u.created_at, u.created_at
FROM users u
INNER JOIN (
    SELECT 'aiden.park@demo.example.com' AS email,
           'Aiden Park' AS display_name,
           'Web developer who turns Figma files into working pages' AS headline,
           'Computer science senior. Rebuilt a department website so it works with screen readers.' AS background,
           'Use AI to summarise long research papers for first-year students.' AS mission,
           'Every student has a patient tutor available at any hour.' AS vision,
           'project_partner' AS collaboration_type,
           '5_to_10' AS time_commitment,
           'Weekends' AS availability,
           'hybrid' AS work_mode,
           'Likes to sketch ideas together in person before building anything.' AS working_preferences,
           'SJSU' AS campus,
           'Sunnyvale' AS city,
           'aiden.park@demo.example.com' AS contact_email,
           'https://www.linkedin.com/in/example-aiden-park' AS contact_link,
           'private' AS contact_visibility
    UNION ALL
    SELECT 'sofia.martinez@demo.example.com',
           'Sofia Martinez',
           'JavaScript and CSS enthusiast looking for a backend partner',
           'Computer science junior. Teaching assistant for an introductory web development course.',
           'Let campus clinics offer online check-in to cut wait times.',
           'Healthcare that is easier to navigate for everyone.',
           'cofounder',
           'over_20',
           'Weekends',
           'remote',
           'Pair programming over video with a shared to-do list.',
           'SJSU',
           'San Jose',
           NULL,
           'https://www.linkedin.com/in/example-sofia-martinez',
           'connections'
    UNION ALL
    SELECT 'ethan.nguyen@demo.example.com',
           'Ethan Nguyen',
           'Product designer looking for developers to build with',
           'Human-computer interaction senior. Ran usability tests for a campus mobile app.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'cofounder',
           'over_20',
           'Flexible, message me',
           'in_person',
           'Weekly video call, everything else in a group chat.',
           'SJSU',
           'San Jose',
           'ethan.nguyen@demo.example.com',
           'https://github.com/example-ethannguyen',
           'public'
    UNION ALL
    SELECT 'olivia.patel@demo.example.com',
           'Olivia Patel',
           'Business student who has already talked to 50 potential customers',
           'Business administration sophomore. Sales intern at a software company.',
           'Build an app that helps students find carpools to campus.',
           'Campuses that measurably cut their emissions every year.',
           'project_partner',
           '5_to_10',
           'Weekday evenings',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'Milpitas',
           'olivia.patel@demo.example.com',
           NULL,
           'public'
    UNION ALL
    SELECT 'lucas.kim@demo.example.com',
           'Lucas Kim',
           'Finance student interested in startups and fintech',
           'Economics junior. Built financial models for a startup competition team.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'cofounder',
           'over_20',
           'Weekday evenings and Sunday afternoons',
           'remote',
           'Weekly video call, everything else in a group chat.',
           'SJSU',
           'San Jose',
           NULL,
           NULL,
           'connections'
    UNION ALL
    SELECT 'emma.johnson@demo.example.com',
           'Emma Johnson',
           'Visual designer with a portfolio of brand and app work',
           'Design senior. Two years of freelance branding work for small businesses.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'project_partner',
           '5_to_10',
           'Friday afternoons',
           'remote',
           'Works best in focused blocks; replies to messages within a day.',
           'SJSU',
           'Santa Clara',
           'emma.johnson@demo.example.com',
           NULL,
           'connections'
    UNION ALL
    SELECT 'noah.garcia@demo.example.com',
           'Noah Garcia',
           'Frontend developer who cares about accessible interfaces',
           'Software engineering senior. Freelances simple websites for local restaurants.',
           'Build a food-pantry inventory app for community organisations.',
           'Nonprofits get the same quality of software as big companies.',
           'project_partner',
           '10_to_20',
           'Weekends',
           'hybrid',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'San Jose',
           'noah.garcia@demo.example.com',
           NULL,
           'public'
    UNION ALL
    SELECT 'ava.thompson@demo.example.com',
           'Ava Thompson',
           'Journalism student looking for a product to tell stories about',
           'Communication studies junior. Ran user interviews for a campus research lab.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'project_partner',
           '10_to_20',
           'Monday, Wednesday and Friday mornings',
           'remote',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'San Jose',
           'ava.thompson@demo.example.com',
           'https://www.linkedin.com/in/example-ava-thompson',
           'connections'
    UNION ALL
    SELECT 'liam.tran@demo.example.com',
           'Liam Tran',
           'Server-side engineer looking for a product-minded partner',
           'Computer science senior. Maintains the backend for a campus club''s event sign-up site.',
           'Help students split rent and bills without awkward reminders.',
           'Young people graduate knowing how to manage money.',
           'study_partner',
           '5_to_10',
           'Weekends',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'Milpitas',
           'liam.tran@demo.example.com',
           'https://www.linkedin.com/in/example-liam-tran',
           'public'
    UNION ALL
    SELECT 'isabella.rossi@demo.example.com',
           'Isabella Rossi',
           'Marketing student with an idea and no engineers yet',
           'Marketing sophomore. Ran outreach for a campus hackathon with 300 participants.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'cofounder',
           '10_to_20',
           'Friday afternoons',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'Santa Clara',
           'isabella.rossi@demo.example.com',
           'https://www.linkedin.com/in/example-isabella-rossi',
           'public'
    UNION ALL
    SELECT 'mateo.hernandez@demo.example.com',
           'Mateo Hernandez',
           'Visual designer with a portfolio of brand and app work',
           'Design sophomore. Two years of freelance branding work for small businesses.',
           'Build an app that helps students find carpools to campus.',
           'Campuses that measurably cut their emissions every year.',
           'project_partner',
           '5_to_10',
           'Most evenings after 6 pm',
           'remote',
           'Works best in focused blocks; replies to messages within a day.',
           'SJSU',
           'San Jose',
           'mateo.hernandez@demo.example.com',
           'https://www.linkedin.com/in/example-mateo-hernandez',
           'public'
    UNION ALL
    SELECT 'mia.wong@demo.example.com',
           'Mia Wong',
           'Computer science student focused on applied machine learning',
           'Computer science graduate. Undergraduate researcher in a computer vision lab. Now working in industry and happy to mentor current students.',
           'Build an app that organises pickup games on campus.',
           'Staying active is as easy as checking your phone.',
           'mentor',
           'under_5',
           'Friday afternoons',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'San Jose',
           'mia.wong@demo.example.com',
           NULL,
           'connections'
    UNION ALL
    SELECT 'elijah.brooks@demo.example.com',
           'Elijah Brooks',
           'Software engineering student who loves building for phones',
           'Software engineering junior. Published a small habit-tracker app with a few hundred users.',
           'Build a medication reminder that works for elderly patients.',
           'Healthcare that is easier to navigate for everyone.',
           'study_partner',
           'under_5',
           'Flexible, message me',
           'remote',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'SJSU',
           'Sunnyvale',
           NULL,
           'https://github.com/example-elijahbrooks',
           'connections'
    UNION ALL
    SELECT 'harper.singh@demo.example.com',
           'Harper Singh',
           'Aspiring product manager who writes clear specs',
           'Management information systems senior. Product intern at a fintech startup.',
           'Build a study assistant that turns lecture notes into practice questions.',
           'Every student has a patient tutor available at any hour.',
           'cofounder',
           '10_to_20',
           'Most evenings after 6 pm',
           'remote',
           'Works best in focused blocks; replies to messages within a day.',
           'SJSU',
           'San Jose',
           NULL,
           'https://github.com/example-harpersingh',
           'public'
    UNION ALL
    SELECT 'james.okafor@demo.example.com',
           'James Okafor',
           'Journalism student looking for a product to tell stories about',
           'Communication studies senior. Ran user interviews for a campus research lab.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'cofounder',
           'over_20',
           'Weekends',
           'hybrid',
           'Pair programming over video with a shared to-do list.',
           'SJSU',
           'San Jose',
           'james.okafor@demo.example.com',
           'https://www.linkedin.com/in/example-james-okafor',
           'public'
    UNION ALL
    SELECT 'amelia.lopez@demo.example.com',
           'Amelia Lopez',
           'Product-minded student looking for a technical cofounder',
           'Business senior with a computer science minor. Runs the product club''s speaker series.',
           'Build a budgeting tool for students on financial aid.',
           'Young people graduate knowing how to manage money.',
           'mentee',
           '5_to_10',
           'Tuesday and Thursday afternoons',
           'hybrid',
           'Weekly video call, everything else in a group chat.',
           'De Anza College',
           'Cupertino',
           'amelia.lopez@demo.example.com',
           'https://github.com/example-amelialopez',
           'private'
    UNION ALL
    SELECT 'benjamin.cho@demo.example.com',
           'Benjamin Cho',
           'Web developer who turns Figma files into working pages',
           'Computer science senior. Teaching assistant for an introductory web development course.',
           'Use AI to summarise long research papers for first-year students.',
           'Every student has a patient tutor available at any hour.',
           'project_partner',
           '10_to_20',
           'Friday afternoons',
           'in_person',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'SJSU',
           'Campbell',
           NULL,
           'https://github.com/example-benjamincho',
           'private'
    UNION ALL
    SELECT 'charlotte.reyes@demo.example.com',
           'Charlotte Reyes',
           'Statistics student looking for real data to work on',
           'Economics and data science sophomore. Research assistant on a public-health survey.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'cofounder',
           '10_to_20',
           'Weekday evenings',
           'in_person',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'SJSU',
           'Campbell',
           'charlotte.reyes@demo.example.com',
           'https://www.linkedin.com/in/example-charlotte-reyes',
           'connections'
    UNION ALL
    SELECT 'henry.adeyemi@demo.example.com',
           'Henry Adeyemi',
           'Business and CS student who bridges users and engineers',
           'Business graduate student with a computer science minor. Runs the product club''s speaker series.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'project_partner',
           '10_to_20',
           'Most evenings after 6 pm',
           'remote',
           'Weekly video call, everything else in a group chat.',
           'SJSU',
           'San Jose',
           NULL,
           'https://github.com/example-henryadeyemi',
           'private'
    UNION ALL
    SELECT 'evelyn.shah@demo.example.com',
           'Evelyn Shah',
           'Web developer who turns Figma files into working pages',
           'Software engineering freshman. Freelances simple websites for local restaurants.',
           'Show students the energy use of campus buildings in real time.',
           'Campuses that measurably cut their emissions every year.',
           'study_partner',
           'under_5',
           'Tuesday and Thursday afternoons',
           'in_person',
           'Pair programming over video with a shared to-do list.',
           'Santa Clara University',
           'Santa Clara',
           'evelyn.shah@demo.example.com',
           'https://www.linkedin.com/in/example-evelyn-shah',
           'connections'
    UNION ALL
    SELECT 'alexander.lin@demo.example.com',
           'Alexander Lin',
           'Marketing student with an idea and no engineers yet',
           'Marketing junior. Grew a student club''s Instagram from 200 to 3,000 followers.',
           'Build an app that organises pickup games on campus.',
           'Staying active is as easy as checking your phone.',
           'cofounder',
           '10_to_20',
           'Weekends',
           'hybrid',
           'Pair programming over video with a shared to-do list.',
           'SJSU',
           'San Jose',
           NULL,
           NULL,
           'connections'
    UNION ALL
    SELECT 'abigail.flores@demo.example.com',
           'Abigail Flores',
           'Marketing student with an idea and no engineers yet',
           'Marketing senior. Grew a student club''s Instagram from 200 to 3,000 followers.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'project_partner',
           '10_to_20',
           'Flexible, message me',
           'hybrid',
           'Notion for planning, GitHub issues for tasks, Discord for chat.',
           'SJSU',
           'Campbell',
           NULL,
           'https://github.com/example-abigailflores',
           'connections'
    UNION ALL
    SELECT 'daniel.kowalski@demo.example.com',
           'Daniel Kowalski',
           'Web developer who turns Figma files into working pages',
           'Software engineering junior. Freelances simple websites for local restaurants.',
           'Build a medication reminder that works for elderly patients.',
           'Healthcare that is easier to navigate for everyone.',
           'study_partner',
           '5_to_10',
           'Weekday evenings',
           'hybrid',
           'Weekly video call, everything else in a group chat.',
           'Mission College',
           'Santa Clara',
           'daniel.kowalski@demo.example.com',
           NULL,
           'private'
    UNION ALL
    SELECT 'emily.ramirez@demo.example.com',
           'Emily Ramirez',
           'Finance student interested in startups and fintech',
           'Economics junior. Built financial models for a startup competition team.',
           'Help students split rent and bills without awkward reminders.',
           'Young people graduate knowing how to manage money.',
           'cofounder',
           'over_20',
           'Flexible, message me',
           'in_person',
           'Works best in focused blocks; replies to messages within a day.',
           'SJSU',
           'San Jose',
           NULL,
           'https://www.linkedin.com/in/example-emily-ramirez',
           'connections'
    UNION ALL
    SELECT 'michael.huang@demo.example.com',
           'Michael Huang',
           'Statistics student looking for real data to work on',
           'Data science freshman. Built a dashboard that tracks study-room usage on campus.',
           'Build a food-pantry inventory app for community organisations.',
           'Nonprofits get the same quality of software as big companies.',
           'study_partner',
           '5_to_10',
           'Most evenings after 6 pm',
           'in_person',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'SJSU',
           'San Jose',
           'michael.huang@demo.example.com',
           'https://www.linkedin.com/in/example-michael-huang',
           'connections'
    UNION ALL
    SELECT 'ella.fischer@demo.example.com',
           'Ella Fischer',
           'Android and iOS developer looking for an idea worth building',
           'Software engineering senior. Published a small habit-tracker app with a few hundred users.',
           'Build a platform where student musicians can book local gigs.',
           'Artists can make a living from their local community.',
           'cofounder',
           'over_20',
           'Tuesday and Thursday afternoons',
           'in_person',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'San Jose',
           'ella.fischer@demo.example.com',
           'https://github.com/example-ellafischer',
           'connections'
    UNION ALL
    SELECT 'sebastian.cruz@demo.example.com',
           'Sebastian Cruz',
           'Android and iOS developer looking for an idea worth building',
           'Software engineering senior. Published a small habit-tracker app with a few hundred users.',
           'Help local artists sell prints and commissions online.',
           'Artists can make a living from their local community.',
           'project_partner',
           '5_to_10',
           'Friday afternoons',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'San Jose',
           NULL,
           NULL,
           'connections'
    UNION ALL
    SELECT 'scarlett.mehta@demo.example.com',
           'Scarlett Mehta',
           'CS student who enjoys databases more than most people should',
           'Computer science senior. Maintains the backend for a campus club''s event sign-up site.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'cofounder',
           '10_to_20',
           'Weekday evenings and Sunday afternoons',
           'hybrid',
           'Notion for planning, GitHub issues for tasks, Discord for chat.',
           'SJSU',
           'San Jose',
           'scarlett.mehta@demo.example.com',
           NULL,
           'public'
    UNION ALL
    SELECT 'jack.sullivan@demo.example.com',
           'Jack Sullivan',
           'Computer science student focused on applied machine learning',
           'Data science sophomore. Fine-tuned a text classifier for a nonprofit''s support inbox.',
           'Start an open-source library that other student teams actually use.',
           'Students learn to code by contributing to real projects.',
           'cofounder',
           'over_20',
           'Flexible, message me',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'San Jose',
           'jack.sullivan@demo.example.com',
           'https://www.linkedin.com/in/example-jack-sullivan',
           'private'
    UNION ALL
    SELECT 'grace.tanaka@demo.example.com',
           'Grace Tanaka',
           'Computer science student focused on applied machine learning',
           'Computer science senior. Undergraduate researcher in a computer vision lab.',
           'Make a game that teaches basic programming concepts.',
           'Games that people remember long after they stop playing.',
           'study_partner',
           'under_5',
           'Tuesday and Thursday afternoons',
           'in_person',
           'Likes to sketch ideas together in person before building anything.',
           'SJSU',
           'Milpitas',
           'grace.tanaka@demo.example.com',
           NULL,
           'private'
    UNION ALL
    SELECT 'owen.ibrahim@demo.example.com',
           'Owen Ibrahim',
           'Visual designer with a portfolio of brand and app work',
           'Graphic design freshman. Designed posters and social media for the student union.',
           'Match volunteers with local nonprofits that need tech help.',
           'Nonprofits get the same quality of software as big companies.',
           'cofounder',
           '10_to_20',
           'Most evenings after 6 pm',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'Mission College',
           'Santa Clara',
           'owen.ibrahim@demo.example.com',
           'https://github.com/example-owenibrahim',
           'connections'
    UNION ALL
    SELECT 'chloe.bennett@demo.example.com',
           'Chloe Bennett',
           'Writer who explains technical things in plain language',
           'English senior. Writes documentation for an open-source project.',
           'Build a safe marketplace for students to trade used textbooks.',
           'Small sellers can open an online shop in an afternoon.',
           'study_partner',
           'under_5',
           'Weekday evenings',
           'hybrid',
           'Weekly video call, everything else in a group chat.',
           'SJSU',
           'Santa Clara',
           'chloe.bennett@demo.example.com',
           'https://github.com/example-chloebennett',
           'connections'
    UNION ALL
    SELECT 'gabriel.silva@demo.example.com',
           'Gabriel Silva',
           'Software engineering student who loves building for phones',
           'Computer engineering senior. Interned on a mobile team at a local startup.',
           'Plan group trips with a shared budget and itinerary.',
           'Travel planning that does not need ten browser tabs.',
           'cofounder',
           'over_20',
           'Weekday evenings',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'Sunnyvale',
           'gabriel.silva@demo.example.com',
           'https://github.com/example-gabrielsilva',
           'public'
    UNION ALL
    SELECT 'zoe.kaur@demo.example.com',
           'Zoe Kaur',
           'Business and CS student who bridges users and engineers',
           'Management information systems senior. Product intern at a fintech startup.',
           'Make a game that teaches basic programming concepts.',
           'Games that people remember long after they stop playing.',
           'project_partner',
           '10_to_20',
           'Weekday evenings and Sunday afternoons',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'Sunnyvale',
           'zoe.kaur@demo.example.com',
           NULL,
           'public'
    UNION ALL
    SELECT 'leo.petrov@demo.example.com',
           'Leo Petrov',
           'Growth and sales person looking for builders',
           'Marketing junior. Grew a student club''s Instagram from 200 to 3,000 followers.',
           'Build an app that organises pickup games on campus.',
           'Staying active is as easy as checking your phone.',
           'cofounder',
           'over_20',
           'Monday, Wednesday and Friday mornings',
           'hybrid',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'SJSU',
           'San Jose',
           'leo.petrov@demo.example.com',
           'https://www.linkedin.com/in/example-leo-petrov',
           'connections'
    UNION ALL
    SELECT 'lily.nakamura@demo.example.com',
           'Lily Nakamura',
           'Data analyst who likes turning spreadsheets into decisions',
           'Statistics sophomore. Analysed ridership data for a city transit internship.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'cofounder',
           '10_to_20',
           'Monday, Wednesday and Friday mornings',
           'in_person',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'Santa Clara',
           NULL,
           'https://www.linkedin.com/in/example-lily-nakamura',
           'connections'
    UNION ALL
    SELECT 'ryan.castillo@demo.example.com',
           'Ryan Castillo',
           'Backend developer who likes clean, well-tested APIs',
           'Software engineering senior. Summer intern on a logistics team, mostly PHP and PostgreSQL.',
           'Let campus clinics offer online check-in to cut wait times.',
           'Healthcare that is easier to navigate for everyone.',
           'project_partner',
           '10_to_20',
           'Most evenings after 6 pm',
           'hybrid',
           'Weekly video call, everything else in a group chat.',
           'SJSU',
           'San Jose',
           'ryan.castillo@demo.example.com',
           'https://www.linkedin.com/in/example-ryan-castillo',
           'connections'
    UNION ALL
    SELECT 'hannah.osei@demo.example.com',
           'Hannah Osei',
           'Aspiring product manager who writes clear specs',
           'Business administration junior. Led a five-person team in a campus startup competition.',
           'Start an open-source library that other student teams actually use.',
           'Students learn to code by contributing to real projects.',
           'cofounder',
           '10_to_20',
           'Most evenings after 6 pm',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'Foothill College',
           'Los Altos Hills',
           'hannah.osei@demo.example.com',
           'https://www.linkedin.com/in/example-hannah-osei',
           'connections'
    UNION ALL
    SELECT 'nathan.vu@demo.example.com',
           'Nathan Vu',
           'Finance student interested in startups and fintech',
           'Finance graduate student. Member of the student investment fund.',
           'Build a platform where student musicians can book local gigs.',
           'Artists can make a living from their local community.',
           'project_partner',
           '5_to_10',
           'Most evenings after 6 pm',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'San Jose',
           NULL,
           NULL,
           'private'
    UNION ALL
    SELECT 'aria.gupta@demo.example.com',
           'Aria Gupta',
           'Machine learning student who wants to ship, not just train',
           'Computer science graduate. Undergraduate researcher in a computer vision lab. Now working in industry and happy to mentor current students.',
           'Build a medication reminder that works for elderly patients.',
           'Healthcare that is easier to navigate for everyone.',
           'mentor',
           'under_5',
           'Most evenings after 6 pm',
           'hybrid',
           'Async updates in Slack, one weekly call, and code review on every pull request.',
           'Mission College',
           'Santa Clara',
           NULL,
           NULL,
           'connections'
    UNION ALL
    SELECT 'isaac.moreno@demo.example.com',
           'Isaac Moreno',
           'Statistics student looking for real data to work on',
           'Economics and data science freshman. Research assistant on a public-health survey.',
           'Help campus clubs sell merchandise online without storefront fees.',
           'Small sellers can open an online shop in an afternoon.',
           'study_partner',
           'under_5',
           'Flexible, message me',
           'hybrid',
           'Prefers short daily check-ins and a shared task board.',
           'SJSU',
           'Santa Clara',
           'isaac.moreno@demo.example.com',
           'https://github.com/example-isaacmoreno',
           'public'
    UNION ALL
    SELECT 'layla.haddad@demo.example.com',
           'Layla Haddad',
           'Backend developer who likes clean, well-tested APIs',
           'Software engineering senior. Summer intern on a logistics team, mostly PHP and PostgreSQL.',
           'Make a game that teaches basic programming concepts.',
           'Games that people remember long after they stop playing.',
           'cofounder',
           '10_to_20',
           'Tuesday and Thursday afternoons',
           'hybrid',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'San Jose',
           'layla.haddad@demo.example.com',
           'https://www.linkedin.com/in/example-layla-haddad',
           'public'
    UNION ALL
    SELECT 'caleb.wright@demo.example.com',
           'Caleb Wright',
           'Visual designer with a portfolio of brand and app work',
           'Human-computer interaction graduate student. Ran usability tests for a campus mobile app.',
           'Contribute an accessibility checker to an open-source web framework.',
           'Students learn to code by contributing to real projects.',
           'project_partner',
           '10_to_20',
           'Monday, Wednesday and Friday mornings',
           'hybrid',
           'Pair programming over video with a shared to-do list.',
           'SJSU',
           'San Jose',
           'caleb.wright@demo.example.com',
           'https://github.com/example-calebwright',
           'connections'
    UNION ALL
    SELECT 'nora.jensen@demo.example.com',
           'Nora Jensen',
           'Visual designer with a portfolio of brand and app work',
           'Human-computer interaction sophomore. Ran usability tests for a campus mobile app.',
           'Build a platform where student musicians can book local gigs.',
           'Artists can make a living from their local community.',
           'project_partner',
           '10_to_20',
           'Friday afternoons',
           'hybrid',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'De Anza College',
           'Cupertino',
           'nora.jensen@demo.example.com',
           'https://www.linkedin.com/in/example-nora-jensen',
           'public'
    UNION ALL
    SELECT 'adrian.le@demo.example.com',
           'Adrian Le',
           'Backend developer who likes clean, well-tested APIs',
           'Computer science sophomore. Maintains the backend for a campus club''s event sign-up site.',
           'Build a food-pantry inventory app for community organisations.',
           'Nonprofits get the same quality of software as big companies.',
           'study_partner',
           'under_5',
           'Weekday evenings and Sunday afternoons',
           'hybrid',
           'Works best in focused blocks; replies to messages within a day.',
           'SJSU',
           'Santa Clara',
           NULL,
           NULL,
           'public'
    UNION ALL
    SELECT 'maya.robinson@demo.example.com',
           'Maya Robinson',
           'Data analyst who likes turning spreadsheets into decisions',
           'Economics and data science freshman. Research assistant on a public-health survey.',
           'Show students the energy use of campus buildings in real time.',
           'Campuses that measurably cut their emissions every year.',
           'mentee',
           '5_to_10',
           'Monday, Wednesday and Friday mornings',
           'hybrid',
           'Pair programming over video with a shared to-do list.',
           'SJSU',
           'Milpitas',
           'maya.robinson@demo.example.com',
           'https://www.linkedin.com/in/example-maya-robinson',
           'public'
    UNION ALL
    SELECT 'julian.ortega@demo.example.com',
           'Julian Ortega',
           'Software engineering student who loves building for phones',
           'Software engineering junior. Published a small habit-tracker app with a few hundred users.',
           'Build a tool that turns course syllabi into a weekly study plan.',
           'No student drops a class because they could not find help.',
           'cofounder',
           '10_to_20',
           'Weekday evenings and Sunday afternoons',
           'in_person',
           'Notion for planning, GitHub issues for tasks, Discord for chat.',
           'SJSU',
           'San Jose',
           'julian.ortega@demo.example.com',
           NULL,
           'private'
    UNION ALL
    SELECT 'ruby.chang@demo.example.com',
           'Ruby Chang',
           'CS student who enjoys databases more than most people should',
           'Software engineering graduate student. Summer intern on a logistics team, mostly PHP and PostgreSQL.',
           'Make a simple training planner for amateur runners.',
           'Staying active is as easy as checking your phone.',
           'project_partner',
           '10_to_20',
           'Weekday evenings and Sunday afternoons',
           'hybrid',
           'Notion for planning, GitHub issues for tasks, Discord for chat.',
           'SJSU',
           'San Jose',
           'ruby.chang@demo.example.com',
           'https://www.linkedin.com/in/example-ruby-chang',
           'public'
    UNION ALL
    SELECT 'kai.mitchell@demo.example.com',
           'Kai Mitchell',
           'Computer science student focused on applied machine learning',
           'Computer science senior. Undergraduate researcher in a computer vision lab.',
           'Show students the energy use of campus buildings in real time.',
           'Campuses that measurably cut their emissions every year.',
           'cofounder',
           'over_20',
           'Weekday evenings',
           'hybrid',
           'Likes to sketch ideas together in person before building anything.',
           'SJSU',
           'San Jose',
           'kai.mitchell@demo.example.com',
           'https://www.linkedin.com/in/example-kai-mitchell',
           'private'
    UNION ALL
    SELECT 'leah.abramov@demo.example.com',
           'Leah Abramov',
           'Backend developer who likes clean, well-tested APIs',
           'Software engineering junior. Summer intern on a logistics team, mostly PHP and PostgreSQL.',
           'Help students split rent and bills without awkward reminders.',
           'Young people graduate knowing how to manage money.',
           'study_partner',
           '5_to_10',
           'Flexible, message me',
           'remote',
           'Clear weekly goals, honest feedback, and no meetings without an agenda.',
           'SJSU',
           'San Jose',
           'leah.abramov@demo.example.com',
           'https://github.com/example-leahabramov',
           'connections'
) AS p ON p.email = u.email;

-- ---------------------------------------------------------------------------
-- Skills (offered / wanted) and interests
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO profile_skills (user_id, skill_id, skill_type)
SELECT u.id, s.id, x.skill_type
FROM (
    SELECT 'aiden.park@demo.example.com' AS email, 'Frontend Development' AS skill, 'offered' AS skill_type
    UNION ALL SELECT 'aiden.park@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'aiden.park@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'aiden.park@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'aiden.park@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Sales', 'offered'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'Finance', 'offered'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'SQL and Databases', 'wanted'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Content Writing', 'offered'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Sales', 'offered'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Public Speaking', 'offered'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Graphic Design', 'wanted'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'Product Management', 'offered'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Content Writing', 'offered'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Product Management', 'offered'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'SQL and Databases', 'wanted'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'Public Speaking', 'wanted'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Product Management', 'offered'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Sales', 'offered'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'Sales', 'offered'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Finance', 'offered'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Business Strategy', 'wanted'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Graphic Design', 'wanted'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Content Writing', 'offered'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Research', 'offered'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Graphic Design', 'wanted'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Product Management', 'wanted'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Product Management', 'offered'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Marketing', 'offered'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Sales', 'offered'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Public Speaking', 'offered'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Data Analysis', 'wanted'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'Business Strategy', 'wanted'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Product Management', 'offered'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Public Speaking', 'offered'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Backend Development', 'wanted'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Finance', 'offered'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Business Strategy', 'offered'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Business Strategy', 'wanted'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'Business Strategy', 'wanted'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'UI/UX Design', 'offered'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Graphic Design', 'offered'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Content Writing', 'offered'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Mobile Development', 'wanted'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'Public Speaking', 'wanted'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Mobile Development', 'offered'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Frontend Development', 'offered'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Graphic Design', 'wanted'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Marketing', 'wanted'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'Machine Learning', 'offered'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'Business Strategy', 'wanted'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'UI/UX Design', 'wanted'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Backend Development', 'offered'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'SQL and Databases', 'offered'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Data Analysis', 'offered'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Product Management', 'wanted'
) AS x
INNER JOIN users u ON u.email = x.email
INNER JOIN profiles p ON p.user_id = u.id
INNER JOIN skills s ON s.name = x.skill;

INSERT IGNORE INTO profile_interests (user_id, interest_id)
SELECT u.id, i.id
FROM (
    SELECT 'aiden.park@demo.example.com' AS email, 'Artificial Intelligence' AS interest
    UNION ALL SELECT 'aiden.park@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'aiden.park@demo.example.com', 'Education'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'sofia.martinez@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'Education'
    UNION ALL SELECT 'ethan.nguyen@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'olivia.patel@demo.example.com', 'Open Source'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'lucas.kim@demo.example.com', 'Education'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'emma.johnson@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'Gaming'
    UNION ALL SELECT 'noah.garcia@demo.example.com', 'Travel'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Education'
    UNION ALL SELECT 'ava.thompson@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'Fintech'
    UNION ALL SELECT 'liam.tran@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Fintech'
    UNION ALL SELECT 'isabella.rossi@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'mateo.hernandez@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'mia.wong@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'elijah.brooks@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'harper.singh@demo.example.com', 'Gaming'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Education'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'james.okafor@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Fintech'
    UNION ALL SELECT 'amelia.lopez@demo.example.com', 'Travel'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'Gaming'
    UNION ALL SELECT 'benjamin.cho@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'charlotte.reyes@demo.example.com', 'Fintech'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Education'
    UNION ALL SELECT 'henry.adeyemi@demo.example.com', 'Open Source'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'evelyn.shah@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'alexander.lin@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'abigail.flores@demo.example.com', 'Education'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Open Source'
    UNION ALL SELECT 'daniel.kowalski@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Fintech'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'emily.ramirez@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'michael.huang@demo.example.com', 'Travel'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Fintech'
    UNION ALL SELECT 'ella.fischer@demo.example.com', 'Education'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Travel'
    UNION ALL SELECT 'sebastian.cruz@demo.example.com', 'Open Source'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'Open Source'
    UNION ALL SELECT 'scarlett.mehta@demo.example.com', 'Gaming'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Open Source'
    UNION ALL SELECT 'jack.sullivan@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Gaming'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'grace.tanaka@demo.example.com', 'Travel'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'owen.ibrahim@demo.example.com', 'Fintech'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Gaming'
    UNION ALL SELECT 'chloe.bennett@demo.example.com', 'Travel'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Travel'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Education'
    UNION ALL SELECT 'gabriel.silva@demo.example.com', 'Gaming'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Gaming'
    UNION ALL SELECT 'zoe.kaur@demo.example.com', 'Open Source'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'leo.petrov@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'Education'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'lily.nakamura@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'ryan.castillo@demo.example.com', 'Education'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Open Source'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Gaming'
    UNION ALL SELECT 'hannah.osei@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'nathan.vu@demo.example.com', 'Open Source'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'aria.gupta@demo.example.com', 'Travel'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'E-commerce'
    UNION ALL SELECT 'isaac.moreno@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Gaming'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'layla.haddad@demo.example.com', 'Travel'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Open Source'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Artificial Intelligence'
    UNION ALL SELECT 'caleb.wright@demo.example.com', 'Travel'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Open Source'
    UNION ALL SELECT 'nora.jensen@demo.example.com', 'Education'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'Travel'
    UNION ALL SELECT 'adrian.le@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'Social Impact'
    UNION ALL SELECT 'maya.robinson@demo.example.com', 'Music and Arts'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Education'
    UNION ALL SELECT 'julian.ortega@demo.example.com', 'Healthcare'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Sports and Fitness'
    UNION ALL SELECT 'ruby.chang@demo.example.com', 'Travel'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'Climate and Sustainability'
    UNION ALL SELECT 'kai.mitchell@demo.example.com', 'Fintech'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Fintech'
    UNION ALL SELECT 'leah.abramov@demo.example.com', 'Social Impact'
) AS x
INNER JOIN users u ON u.email = x.email
INNER JOIN profiles p ON p.user_id = u.id
INNER JOIN interests i ON i.name = x.interest;

-- ---------------------------------------------------------------------------
-- Interest Map examples for testing personalized Discover matching.
-- These rows are inserted only when the demo account does not already have
-- the same card, so re-running this seed does not overwrite user edits.
-- ---------------------------------------------------------------------------
INSERT INTO profile_interest_cards (
    user_id, interest_name, tags, collaboration_type, time_commitment,
    availability, work_mode, working_preferences, offered_skills,
    wanted_skills, sort_order
)
SELECT u.id, x.interest_name, x.tags, x.collaboration_type, x.time_commitment,
       x.availability, x.work_mode, x.working_preferences,
       x.offered_skills, x.wanted_skills, x.sort_order
FROM (
    SELECT 'lucas.kim@demo.example.com' AS email, 'Fintech' AS interest_name,
           '["fintech", "payments", "startups"]' AS tags,
           'cofounder' AS collaboration_type, 'over_20' AS time_commitment,
           'Weekday evenings' AS availability, 'remote' AS work_mode,
           'Weekly video call and a shared task board.' AS working_preferences,
           '[]' AS offered_skills, '[]' AS wanted_skills, 0 AS sort_order
    UNION ALL
    SELECT 'emily.ramirez@demo.example.com', 'Fintech',
           '["fintech", "payments", "financial inclusion"]',
           'project_partner', '5_to_10', 'Weekday evenings', 'hybrid',
           'Likes clear weekly goals and async updates.', '[]', '[]', 0
    UNION ALL
    SELECT 'ella.fischer@demo.example.com', 'Fintech',
           '["fintech", "payments", "product design"]',
           'project_partner', '5_to_10', 'Friday afternoons', 'hybrid',
           'Prefers short check-ins and visual brainstorming.', '[]', '[]', 0
    UNION ALL
    SELECT 'kai.mitchell@demo.example.com', 'Fintech',
           '["fintech", "data", "startups"]',
           'cofounder', '10_to_20', 'Most evenings after 6 pm', 'remote',
           'Works best with focused blocks and written decisions.', '[]', '[]', 0
    UNION ALL
    SELECT 'leah.abramov@demo.example.com', 'Fintech',
           '["fintech", "payments", "data"]',
           'project_partner', '5_to_10', 'Weekends', 'hybrid',
           'Enjoys pairing on technical decisions.', '[]', '[]', 0
    UNION ALL
    SELECT 'aiden.park@demo.example.com', 'Artificial Intelligence',
           '["ai", "machine learning", "education"]',
           'cofounder', '5_to_10', 'Weekends', 'hybrid',
           'Likes to prototype together before implementation.', '[]', '[]', 0
    UNION ALL
    SELECT 'ethan.nguyen@demo.example.com', 'Artificial Intelligence',
           '["ai", "machine learning", "education"]',
           'cofounder', 'over_20', 'Flexible, message me', 'in_person',
           'Prefers weekly video calls and a shared task board.', '[]', '[]', 0
    UNION ALL
    SELECT 'mia.wong@demo.example.com', 'Artificial Intelligence',
           '["ai", "machine learning", "computer vision"]',
           'mentor', 'under_5', 'Friday afternoons', 'remote',
           'Clear weekly goals and focused feedback.', '[]', '[]', 0
    UNION ALL
    SELECT 'ava.thompson@demo.example.com', 'Education',
           '["education", "edtech", "learning"]',
           'project_partner', '10_to_20', 'Monday mornings', 'remote',
           'Likes short check-ins and a shared task board.', '[]', '[]', 0
    UNION ALL
    SELECT 'lily.nakamura@demo.example.com', 'Education',
           '["education", "edtech", "learning"]',
           'study_partner', '5_to_10', 'Weekends', 'hybrid',
           'Prefers pair programming and written notes.', '[]', '[]', 0
) AS x
INNER JOIN users u ON u.email = x.email
INNER JOIN profiles p ON p.user_id = u.id
WHERE NOT EXISTS (
    SELECT 1
    FROM profile_interest_cards existing
    WHERE existing.user_id = u.id
      AND existing.interest_name = x.interest_name
      AND existing.sort_order = x.sort_order
);
