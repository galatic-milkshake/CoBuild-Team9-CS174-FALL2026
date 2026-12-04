-- Gives each Interest Map card its own mission and vision.
-- Run once on databases created before this change (schema.sql already has them).
-- The app works before and after this runs: until then the fields are hidden.
ALTER TABLE profile_interest_cards
    ADD COLUMN mission TEXT NULL AFTER interest_name,
    ADD COLUMN vision TEXT NULL AFTER mission;

-- Profiles used to have one mission and vision. Copy them onto each member's
-- first card so nothing they wrote disappears.
UPDATE profile_interest_cards c
INNER JOIN profiles p ON p.user_id = c.user_id
SET c.mission = p.mission,
    c.vision = p.vision
WHERE c.sort_order = 0;
