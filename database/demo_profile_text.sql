-- Unique, meaningful profile text for the 50 demo accounts in seed_demo_users.sql.
-- Each headline, background, mission and vision matches the person's interests and skills.
-- Run after seed_demo_users.sql. Safe to run more than once: it only updates
-- @demo.example.com profiles and never touches real accounts.

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Frontend dev building AI study tools that students actually open',
    p.background = 'Third-year CS at SJSU. I build React and mobile front ends and spent last summer shipping a flashcard app used by two intro courses. Off campus I coach a youth soccer team.',
    p.mission = 'Build an AI study buddy that turns lecture slides into short practice quizzes, and find a marketer who can get it in front of students.',
    p.vision = 'Every student gets a patient, always-available tutor, no matter what their school can afford.'
WHERE u.email = 'aiden.park@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'UI designer who codes, focused on healthcare and greener online shopping',
    p.background = 'Design and front-end developer at SJSU. I''ve redesigned the booking flow for a student-run clinic and freelance on Shopify themes for small eco brands.',
    p.mission = 'Launch a simple telehealth check-in page for campus clinics, and pair with a backend developer who cares about privacy.',
    p.vision = 'Healthcare and online shopping that are easy to use and kind to the planet.'
WHERE u.email = 'sofia.martinez@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Product designer prototyping AI tools for learning',
    p.background = 'Interaction design student at SJSU. I run usability tests every week in the library and have a Figma kit for edtech dashboards that other students reuse.',
    p.mission = 'Co-found a tool that turns a course syllabus into a weekly AI-generated study plan. I need front-end and mobile developers.',
    p.vision = 'No student drops a class because they didn''t know how to plan for it.'
WHERE u.email = 'ethan.nguyen@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Business student turning climate and health research into products',
    p.background = 'Marketing and sales lead for SJSU''s sustainability club. I interviewed 50 students about campus energy use and helped an open-source health app reach 2,000 downloads.',
    p.mission = 'Build a mobile app that shows each dorm its energy use and turns savings into a friendly competition.',
    p.vision = 'Campuses that measure and cut their footprint because students want to, not because they''re told to.'
WHERE u.email = 'olivia.patel@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Finance student building payment tools for campus startups',
    p.background = 'Finance major at SJSU and treasurer of the entrepreneurship club. I''ve modeled cash flow for three student startups and run the club''s online merch store.',
    p.mission = 'Build a lightweight payments and payout tool so student clubs and pop-up shops can sell online in an afternoon.',
    p.vision = 'Any student with an idea can start taking payments the same day.'
WHERE u.email = 'lucas.kim@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Visual designer who wants to make fitness and shopping apps feel personal',
    p.background = 'Graphic and UI/UX designer at SJSU with a portfolio of brand identities for local gyms and online boutiques. I''m teaching myself how recommendation systems work.',
    p.mission = 'Design an AI-powered workout and gear recommender, and team up with backend and front-end developers to build it.',
    p.vision = 'Apps that feel like a friendly coach instead of a sales pitch.'
WHERE u.email = 'emma.johnson@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Accessibility-minded frontend developer for social impact projects',
    p.background = 'Frontend developer at SJSU. I volunteer with a food bank, built its volunteer sign-up page, and spend weekends on accessible web games.',
    p.mission = 'Build a travel-and-volunteer planner that helps students find service trips. I need a backend and database partner.',
    p.vision = 'Giving back is as easy to plan as a weekend trip.'
WHERE u.email = 'noah.garcia@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Journalism student who explains complex ideas simply, now in edtech',
    p.background = 'Journalism major at SJSU and editor at the campus paper. I write clear guides, run student surveys, and helped design a peer-tutoring program.',
    p.mission = 'Create an edtech product that rewrites dense course readings into plain-language summaries for first-generation students.',
    p.vision = 'Learning materials that respect students'' time and meet them where they are.'
WHERE u.email = 'ava.thompson@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend engineer interested in AI for personal finance',
    p.background = 'CS student at SJSU who loves APIs and databases. I''ve built a budgeting backend in PHP and MySQL and I''m studying for a machine learning certificate.',
    p.mission = 'Study and build an AI expense categorizer for students'' bank exports, with a study partner on the same path.',
    p.vision = 'Young people graduate knowing exactly where their money goes.'
WHERE u.email = 'liam.tran@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Marketer and speaker looking for engineers for a social commerce idea',
    p.background = 'Marketing student at SJSU. I''ve grown two Instagram shops past 10k followers and pitched at three campus startup competitions.',
    p.mission = 'Co-found a marketplace where purchases from student-run shops fund campus mutual-aid groups.',
    p.vision = 'Shopping that strengthens the community you buy from.'
WHERE u.email = 'isabella.rossi@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Designer and researcher making climate data beautiful',
    p.background = 'Graphic design student at SJSU who does climate research with the environmental studies department. I turn datasets into posters and interactive pieces.',
    p.mission = 'Build an interactive climate art installation and app. I need backend and mobile developers.',
    p.vision = 'People feel climate data, not just read it.'
WHERE u.email = 'mateo.hernandez@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'ML student working on computer vision for movement and art',
    p.background = 'Machine learning and data analysis at SJSU. I research computer-vision pose detection for dancers and athletes and mentor two first-year ML students.',
    p.mission = 'Mentor students and build a computer-vision coach that gives feedback on form for dance and sports.',
    p.vision = 'Staying active and creative is as engaging as scrolling a feed.'
WHERE u.email = 'mia.wong@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Mobile developer exploring AI for health and fitness',
    p.background = 'Software engineering student at SJSU and former track athlete. I''ve built two React Native apps and an AI meal logger prototype.',
    p.mission = 'Study mobile and AI together while building a medication and recovery reminder app for student athletes.',
    p.vision = 'Health apps that people keep using after the first week.'
WHERE u.email = 'elijah.brooks@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Aspiring PM who writes clear specs for AI games',
    p.background = 'Business and CS student at SJSU. I''ve written product specs for two game jams and run the gaming club''s tournament operations.',
    p.mission = 'Co-found a party game that uses AI to generate new rounds every time, and find a backend engineer and a UI designer.',
    p.vision = 'Games that bring people together in the same room.'
WHERE u.email = 'harper.singh@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Health and education writer looking to build a product',
    p.background = 'Journalism student at SJSU who covers campus health and education. I research student needs and write clear content for clinics and tutoring centers.',
    p.mission = 'Co-found a health-literacy platform that explains insurance and clinic options to students in plain language.',
    p.vision = 'No student skips care because the system is too confusing.'
WHERE u.email = 'james.okafor@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Product-minded student learning fintech and travel tech',
    p.background = 'Business student at De Anza College who has run budgets for two study-abroad trips. I''m learning product management and want a mentor in tech.',
    p.mission = 'Learn by helping build a group-trip budgeting app that splits costs automatically.',
    p.vision = 'Students can travel without money arguments.'
WHERE u.email = 'amelia.lopez@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Frontend developer building AI shopping and gaming experiences',
    p.background = 'Frontend and mobile developer at SJSU. I''ve built a small e-commerce site and a browser game, and I''m experimenting with AI-generated game assets.',
    p.mission = 'Build an AI-powered in-game store prototype, and partner with someone strong in databases and marketing.',
    p.vision = 'Online stores that are fun to browse, like a good game.'
WHERE u.email = 'benjamin.cho@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Statistics student who finds patterns in commerce and finance data',
    p.background = 'Statistics major at SJSU. I''ve cleaned and analyzed sales data for two local businesses and built SQL dashboards for a fintech club project.',
    p.mission = 'Co-found a sales-insights tool for small online shops, and pair with a designer who can make the data easy to read.',
    p.vision = 'Small sellers make decisions with the same data big companies use.'
WHERE u.email = 'charlotte.reyes@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Business and CS bridge between users and engineers in edtech',
    p.background = 'Business and CS student at SJSU. I run user research for an open-source learning platform and write its product roadmap.',
    p.mission = 'Grow an open-source course-planning tool with student contributors, and find mobile and UI/UX partners.',
    p.vision = 'Free, open tools that every school can adapt.'
WHERE u.email = 'henry.adeyemi@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Frontend developer building greener e-commerce',
    p.background = 'Web and mobile developer at Santa Clara University. I''ve built storefronts for two sustainable fashion brands and care a lot about performance.',
    p.mission = 'Study and build a carbon-footprint label for online stores, with a backend and marketing study partner.',
    p.vision = 'Every checkout shows the true environmental cost.'
WHERE u.email = 'evelyn.shah@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Sales and marketing lead for health, music and fitness ideas',
    p.background = 'Business student at SJSU and DJ for campus events. I''ve sold sponsorships for a music festival and a charity 5K.',
    p.mission = 'Co-found a fitness app that syncs workouts with music tempo. I need backend and front-end developers.',
    p.vision = 'Exercise that feels like a concert.'
WHERE u.email = 'alexander.lin@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Marketing student focused on education commerce',
    p.background = 'Marketing major at SJSU who runs a textbook resale page with 3,000 members. I''m good at sales and talking to students.',
    p.mission = 'Turn the textbook resale page into a real marketplace with a backend and data partner.',
    p.vision = 'No student pays full price for a book they''ll use once.'
WHERE u.email = 'abigail.flores@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Designer and frontend developer for open-source health and AI tools',
    p.background = 'Frontend and UI/UX student at Mission College. I contribute to an open-source patient-intake form project and design icons for AI health apps.',
    p.mission = 'Study backend development while improving an open-source symptom checker''s interface.',
    p.vision = 'Healthcare software that''s open, trustworthy and easy to use.'
WHERE u.email = 'daniel.kowalski@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Finance student working on financial inclusion',
    p.background = 'Finance and business strategy student at SJSU. I volunteer as a tax-prep assistant and research banking access for underbanked families.',
    p.mission = 'Co-found a payments app that helps first-generation students build credit safely. I need backend and front-end developers.',
    p.vision = 'Everyone has access to fair, simple financial tools.'
WHERE u.email = 'emily.ramirez@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Data and ML student who wants to use data for social good',
    p.background = 'Data science student at SJSU. I''ve built ML models for a nonprofit''s donation forecasting and analyzed travel safety data.',
    p.mission = 'Study business strategy and front-end while building a dashboard for local nonprofits.',
    p.vision = 'Nonprofits get the same data tools as tech companies.'
WHERE u.email = 'michael.huang@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Mobile developer designing friendly fintech for students',
    p.background = 'Android and iOS developer at SJSU. I''ve shipped two apps on the Play Store and love product design for money and learning apps.',
    p.mission = 'Co-found a student payments app with a design-first approach. I need backend and graphic design partners.',
    p.vision = 'Managing money feels as easy as sending a message.'
WHERE u.email = 'ella.fischer@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Mobile developer building open-source tools for musicians',
    p.background = 'Frontend and mobile developer at SJSU who plays guitar in two bands. I maintain a small open-source setlist app.',
    p.mission = 'Grow the setlist app into a tour-planning tool for student bands, and find marketing and product partners.',
    p.vision = 'Independent musicians can plan tours without a manager.'
WHERE u.email = 'sebastian.cruz@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend developer who enjoys databases more than most',
    p.background = 'CS student at SJSU who builds backends and mobile apps. I contribute to an open-source game server and built a store backend for an indie game.',
    p.mission = 'Co-found an open-source storefront for indie game developers. I need marketing and UI/UX partners.',
    p.vision = 'Indie creators own their store instead of renting it.'
WHERE u.email = 'scarlett.mehta@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'ML engineer for open-source climate tools',
    p.background = 'CS student at SJSU focused on applied machine learning. I contribute to an open-source air-quality forecasting model.',
    p.mission = 'Co-found an open-source tool that predicts campus energy demand. I need front-end and product partners.',
    p.vision = 'Climate tools that anyone can inspect, improve and use for free.'
WHERE u.email = 'jack.sullivan@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'ML student who loves games and travel',
    p.background = 'CS student at SJSU studying machine learning and game AI. I built a travel-route recommender for a class project.',
    p.mission = 'Study with a partner while building an AI travel game that teaches geography.',
    p.vision = 'Learning feels like an adventure.'
WHERE u.email = 'grace.tanaka@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Designer building fintech for sports clubs and communities',
    p.background = 'Graphic and UI/UX designer at Mission College who plays rec-league basketball. I designed the payment flow for a local youth league.',
    p.mission = 'Co-found an app that handles dues and fundraising for community sports teams. I need backend and mobile developers.',
    p.vision = 'Every kid can play, no matter what their family can pay.'
WHERE u.email = 'owen.ibrahim@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Writer who explains tech in plain language',
    p.background = 'English and marketing student at SJSU. I write game reviews, travel guides and product copy for online shops.',
    p.mission = 'Study data analysis and graphic design while building a travel-gear review site.',
    p.vision = 'Clear, honest reviews that help people buy less and better.'
WHERE u.email = 'chloe.bennett@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Mobile developer building learning games',
    p.background = 'Software engineering student at SJSU who loves building things. I''ve made three educational mobile games and a language-learning travel app.',
    p.mission = 'Co-found a mobile game that teaches languages through travel stories. I need marketing and product partners.',
    p.vision = 'Learning a language feels like exploring a new city.'
WHERE u.email = 'gabriel.silva@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Product strategist for open-source games',
    p.background = 'Business and CS student at SJSU. I''ve led product for an open-source party game with 40 contributors.',
    p.mission = 'Find backend and mobile developers to ship the next version of our open-source game.',
    p.vision = 'Great games built openly by their communities.'
WHERE u.email = 'zoe.kaur@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Growth and sales person looking for builders in AI fitness',
    p.background = 'Business student at SJSU and personal trainer. I''ve grown a fitness coaching page and pitch well in front of investors.',
    p.mission = 'Co-found an AI personal-training app. I need backend and data partners.',
    p.vision = 'Personal coaching that''s affordable for everyone.'
WHERE u.email = 'leo.petrov@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Data analyst turning learning data into better teaching',
    p.background = 'Data analysis student at SJSU who builds SQL reports for the tutoring center. I''m curious about AI in edtech.',
    p.mission = 'Co-found an edtech dashboard that shows teachers which topics students struggle with. I need business and UI/UX partners.',
    p.vision = 'Teachers spend time on students, not on spreadsheets.'
WHERE u.email = 'lily.nakamura@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend developer for health and education data',
    p.background = 'CS student at SJSU who likes clean, well-tested APIs. I built the scheduling backend for a campus health clinic.',
    p.mission = 'Build a secure appointment and tutoring scheduler with front-end and marketing partners.',
    p.vision = 'Students get help the same day they need it.'
WHERE u.email = 'ryan.castillo@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Aspiring PM for open-source sports and gaming projects',
    p.background = 'Product and business student at Foothill College who plays on a college esports team. I organize hackathons and speak at meetups.',
    p.mission = 'Co-found an open-source esports tournament tool. I need backend and mobile developers.',
    p.vision = 'Anyone can run a fair tournament for free.'
WHERE u.email = 'hannah.osei@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Finance student funding open-source music projects',
    p.background = 'Finance and business strategy student at SJSU who produces music on weekends. I''ve modeled budgets for two student music festivals.',
    p.mission = 'Build a crowdfunding page for open-source music tools, with front-end and marketing partners.',
    p.vision = 'Artists can make a living from the tools and music they share.'
WHERE u.email = 'nathan.vu@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'ML student who wants to ship, not just train models',
    p.background = 'Machine learning student at Mission College. I''ve built a model that predicts pharmacy stock shortages and mentor a data science club.',
    p.mission = 'Mentor students and build an AI tool that helps small online pharmacies forecast demand.',
    p.vision = 'Nobody waits for medicine because a shelf was empty.'
WHERE u.email = 'aria.gupta@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Statistics student analyzing sustainable shopping',
    p.background = 'Statistics and data science student at SJSU. I''ve studied how shipping choices affect carbon emissions for online orders.',
    p.mission = 'Study business strategy and UI/UX while building a green-shipping recommendation tool.',
    p.vision = 'The greenest delivery option is also the default one.'
WHERE u.email = 'isaac.moreno@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend developer who loves AI and games',
    p.background = 'CS student at SJSU who likes clean, well-tested APIs. I built the matchmaking backend for a campus game night app.',
    p.mission = 'Co-found an AI-powered travel game. I need marketing and UI/UX partners.',
    p.vision = 'Games that make you want to see the real world.'
WHERE u.email = 'layla.haddad@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Designer bringing open-source AI tools to travelers',
    p.background = 'Graphic and UI/UX designer at SJSU who contributes to an open-source map project. I design for people who travel on a budget.',
    p.mission = 'Design an open-source AI trip planner, and partner with front-end and mobile developers.',
    p.vision = 'Travel planning that''s free and built by travelers.'
WHERE u.email = 'caleb.wright@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Designer and writer for open-source learning and art',
    p.background = 'Content writer and visual designer at De Anza College. I create illustrated tutorials for an open-source drawing app.',
    p.mission = 'Build an open-source art-lesson platform with front-end and mobile developers.',
    p.vision = 'Anyone can learn to draw for free.'
WHERE u.email = 'nora.jensen@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend developer for music, travel and community projects',
    p.background = 'CS student at SJSU who likes clean databases. I built the event backend for a nonprofit music festival.',
    p.mission = 'Study marketing and UI/UX while building a volunteer-musician booking platform.',
    p.vision = 'Live music reaches every community, not just big cities.'
WHERE u.email = 'adrian.le@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Data analyst learning to tell climate stories',
    p.background = 'Data analysis student at SJSU who builds SQL dashboards for a climate nonprofit and plays violin in a community orchestra.',
    p.mission = 'Learn public speaking and UI/UX while presenting climate data to campus groups.',
    p.vision = 'Climate data that moves people to act.'
WHERE u.email = 'maya.robinson@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Full-stack developer for health and education apps',
    p.background = 'Software engineering student at SJSU who builds full-stack web and mobile apps. I shipped a tutoring sign-up app used by 300 students.',
    p.mission = 'Co-found a health-education app for teens. I need graphic design and marketing partners.',
    p.vision = 'Young people get trustworthy health information in their language.'
WHERE u.email = 'julian.ortega@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend and data developer for fitness and travel apps',
    p.background = 'CS student at SJSU who enjoys databases. I built a running-route tracker that logs data from my marathon training.',
    p.mission = 'Build a training planner that adapts to travel schedules, with front-end and marketing partners.',
    p.vision = 'Staying fit is easy even when you''re on the road.'
WHERE u.email = 'ruby.chang@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'ML student building fintech for climate',
    p.background = 'CS student at SJSU focused on applied machine learning. I built a model that scores green investment funds.',
    p.mission = 'Co-found a fintech app that rounds up purchases into climate projects. I need business and UI/UX partners.',
    p.vision = 'Everyday spending quietly funds climate solutions.'
WHERE u.email = 'kai.mitchell@demo.example.com';

UPDATE profiles p INNER JOIN users u ON u.id = p.user_id SET
    p.headline = 'Backend developer building fair fintech',
    p.background = 'CS student at SJSU who likes clean, well-tested APIs. I built a payments sandbox for a fintech class and volunteer teaching budgeting.',
    p.mission = 'Study front-end and product management while building a fair-lending calculator for students.',
    p.vision = 'Loans that people actually understand before they sign.'
WHERE u.email = 'leah.abramov@demo.example.com';
