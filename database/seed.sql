-- Provides sample data for development and demonstrations.
-- Run after schema.sql. INSERT IGNORE keeps this file safe to run more than once.
--
-- Demo accounts (fictional people, demo-only password):
--   maya.chen@example.com      contact visible to: public
--   daniel.ortiz@example.com   contact visible to: connections
--   priya.nair@example.com     contact visible to: public
--   jordan.lee@example.com     contact visible to: private
--   sam.rivera@example.com     contact visible to: connections
-- Password for every demo account: CoBuild-demo-2026

-- ---------------------------------------------------------------------------
-- Users
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO users (email, password_hash) VALUES
    ('maya.chen@example.com',    '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u'),
    ('daniel.ortiz@example.com', '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u'),
    ('priya.nair@example.com',   '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u'),
    ('jordan.lee@example.com',   '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u'),
    ('sam.rivera@example.com',   '$2y$12$qH2RoSjfdOpk3j0dR62ZVu2aDXR4a06DP1NjTs47LFS6aAyDPL18u');

-- ---------------------------------------------------------------------------
-- Profiles (owner: Lin)
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO profiles (
    user_id, display_name, headline, background, mission, vision,
    collaboration_type, time_commitment, availability, work_mode,
    working_preferences, campus, city, contact_email, contact_link,
    contact_visibility
)
SELECT u.id, p.display_name, p.headline, p.background, p.mission, p.vision,
       p.collaboration_type, p.time_commitment, p.availability, p.work_mode,
       p.working_preferences, p.campus, p.city, p.contact_email, p.contact_link,
       p.contact_visibility
FROM users u
INNER JOIN (
    SELECT 'maya.chen@example.com' AS email,
           'Maya Chen' AS display_name,
           'CS senior who loves turning messy backends into clean APIs' AS headline,
           'Computer science senior. Interned on a payments team and built the API for a campus food-pantry app.' AS background,
           'Build a budgeting tool that helps students track financial aid and part-time income.' AS mission,
           'A free money-management app used by community colleges across California.' AS vision,
           'cofounder' AS collaboration_type,
           '10_to_20' AS time_commitment,
           'Weekday evenings and Sunday afternoons' AS availability,
           'hybrid' AS work_mode,
           'Async updates in Slack, one weekly call, and code review on every pull request.' AS working_preferences,
           'SJSU' AS campus,
           'San Jose' AS city,
           'maya.chen@example.com' AS contact_email,
           'https://www.linkedin.com/in/example-maya' AS contact_link,
           'public' AS contact_visibility
    UNION ALL
    SELECT 'daniel.ortiz@example.com', 'Daniel Ortiz',
           'Designer looking for a technical partner',
           'Graphic design major with two years of freelance branding work for local businesses.',
           'Design and launch an app that matches volunteers with local nonprofits.',
           'Make volunteering as easy to find as a restaurant reservation.',
           'project_partner', '5_to_10', 'Tuesday and Thursday afternoons', 'in_person',
           'Prefers sketching ideas together in person before building anything.',
           'SJSU', 'Santa Clara',
           'daniel.ortiz@example.com', NULL,
           'connections'
    UNION ALL
    SELECT 'priya.nair@example.com', 'Priya Nair',
           'Data science student who wants to mentor beginners',
           'Statistics and data science double major. Teaching assistant for intro Python.',
           'Help first-year students get comfortable with data analysis through small real projects.',
           'More students from non-CS majors confident using data in their own field.',
           'mentor', 'under_5', 'Friday mornings', 'remote',
           'Short, focused video calls with a shared notebook.',
           'SJSU', 'San Jose',
           NULL, 'https://github.com/example-priya',
           'public'
    UNION ALL
    SELECT 'jordan.lee@example.com', 'Jordan Lee',
           'Business student with a climate-tech idea',
           'Business administration junior. Ran marketing for the campus sustainability club.',
           'Find engineers to prototype an app that rewards students for low-carbon commuting.',
           'A campus-wide program that measurably cuts commuting emissions.',
           'cofounder', 'over_20', 'Most days after 3 pm', 'hybrid',
           'Moves fast, likes clear weekly goals and a shared task board.',
           'SJSU', 'Oakland',
           'jordan.lee@example.com', NULL,
           'private'
    UNION ALL
    SELECT 'sam.rivera@example.com', 'Sam Rivera',
           'Mobile developer looking for a study group',
           'Software engineering sophomore. Built two small iOS apps for class projects.',
           'Find a study partner for mobile development and algorithms courses.',
           'Ship a mobile game before graduating.',
           'study_partner', '5_to_10', 'Weekends', 'remote',
           'Pair programming over video, with a shared to-do list.',
           'Pasadena City College', 'Pasadena',
           'sam.rivera@example.com', 'https://github.com/example-sam',
           'connections'
) AS p ON p.email = u.email;

-- ---------------------------------------------------------------------------
-- Skills (offered / wanted) and interests
-- ---------------------------------------------------------------------------
INSERT IGNORE INTO profile_skills (user_id, skill_id, skill_type)
SELECT u.id, s.id, x.skill_type
FROM (
    SELECT 'maya.chen@example.com' AS email, 'Backend Development' AS skill, 'offered' AS skill_type
    UNION ALL SELECT 'maya.chen@example.com',    'SQL and Databases',    'offered'
    UNION ALL SELECT 'maya.chen@example.com',    'UI/UX Design',         'wanted'
    UNION ALL SELECT 'maya.chen@example.com',    'Marketing',            'wanted'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'Graphic Design',       'offered'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'UI/UX Design',         'offered'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'Frontend Development', 'wanted'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'Backend Development',  'wanted'
    UNION ALL SELECT 'priya.nair@example.com',   'Data Analysis',        'offered'
    UNION ALL SELECT 'priya.nair@example.com',   'Machine Learning',     'offered'
    UNION ALL SELECT 'priya.nair@example.com',   'Public Speaking',      'wanted'
    UNION ALL SELECT 'jordan.lee@example.com',   'Marketing',            'offered'
    UNION ALL SELECT 'jordan.lee@example.com',   'Business Strategy',    'offered'
    UNION ALL SELECT 'jordan.lee@example.com',   'Mobile Development',   'wanted'
    UNION ALL SELECT 'jordan.lee@example.com',   'Backend Development',  'wanted'
    UNION ALL SELECT 'sam.rivera@example.com',   'Mobile Development',   'offered'
    UNION ALL SELECT 'sam.rivera@example.com',   'Frontend Development', 'offered'
    UNION ALL SELECT 'sam.rivera@example.com',   'Data Analysis',        'wanted'
) AS x
INNER JOIN users u ON u.email = x.email
INNER JOIN profiles p ON p.user_id = u.id
INNER JOIN skills s ON s.name = x.skill;

INSERT IGNORE INTO profile_interests (user_id, interest_id)
SELECT u.id, i.id
FROM (
    SELECT 'maya.chen@example.com' AS email, 'Fintech' AS interest
    UNION ALL SELECT 'maya.chen@example.com',    'Education'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'Social Impact'
    UNION ALL SELECT 'daniel.ortiz@example.com', 'Music and Arts'
    UNION ALL SELECT 'priya.nair@example.com',   'Education'
    UNION ALL SELECT 'priya.nair@example.com',   'Artificial Intelligence'
    UNION ALL SELECT 'jordan.lee@example.com',   'Climate and Sustainability'
    UNION ALL SELECT 'jordan.lee@example.com',   'Social Impact'
    UNION ALL SELECT 'sam.rivera@example.com',   'Gaming'
    UNION ALL SELECT 'sam.rivera@example.com',   'Education'
) AS x
INNER JOIN users u ON u.email = x.email
INNER JOIN profiles p ON p.user_id = u.id
INNER JOIN interests i ON i.name = x.interest;
