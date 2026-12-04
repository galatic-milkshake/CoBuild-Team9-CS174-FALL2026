# Test Results

## Live site, December 3, 2026

- **Site:** <https://robertnicholson.info/cs174/team9/public/>
- **Code on the server:** `main` at commit `2cb5215`, before PR #30 was deployed
- **Run with:** `python3 tests/workflow_test.py https://robertnicholson.info/cs174/team9/public https://robertnicholson.info/cs174/team9`
- **Result:** 39 of 45 checks passed. **Every application check passed.** The 6 failures are deployment checks, which PR #30 fixes once it is uploaded.

| Area | Checks | Passed | Notes |
| --- | --- | --- | --- |
| Deployment (DEP) | 6 | 0 | The team folder shows the server's default page, and files in `app/` can be requested directly. Fixed in PR #30, waiting for upload. |
| Accounts and login (AUTH) | 11 | 11 | Includes wrong password, unknown email, forged CSRF token, invalid email, short password and duplicate email |
| Profile (PROF) | 4 | 4 | New members must complete a profile; an empty name is rejected; a missing profile returns 404 |
| Pages load without PHP errors (UI) | 6 | 6 | Dashboard, Discover, Interest Map, Saved, Connections, Edit profile |
| Discover (DISC) | 4 | 4 | SQL-injection and script text in filters are handled safely |
| Saved profiles (SAVE) | 2 | 2 | |
| Connections (CONN) | 5 | 5 | A request without a message is rejected; a third member cannot accept someone else's request |
| Messaging (MSG) | 7 | 7 | An empty message is rejected; a non-participant cannot open, read through the API, or post into a conversation; logged-out visitors are sent to login |

The run used demo accounts only. It registered `e2e-20261203174042@demo.example.com` and connected two demo members (Lucas Kim and Sofia Martinez). Two earlier runs that day, made while the test script was being written, also registered `e2e-…@demo.example.com` accounts. `database/remove_demo_users.sql` removes all of them.

### Full output

```text
FAIL  DEP-01   Team folder URL opens CoBuild, not the server default page
FAIL  DEP-02   /app/bootstrap.php is not served as a page (status 200)
FAIL  DEP-03   /app/config/config.local.php is not served as a page (status 200)
FAIL  DEP-04   /app/views/partials/header.php is not served as a page (status 200)
FAIL  DEP-05   /app/views/partials/navbar.php is not served as a page (status 500)
FAIL  DEP-06   /app/repositories/user_repository.php is not served as a page (status 200)
PASS  AUTH-08  Logged-out visitor is sent to login from a member page
PASS  AUTH-00  Login page loads
PASS  AUTH-05  Wrong password is rejected with a generic message
PASS  AUTH-06  Unknown email gets the same generic message
PASS  AUTH-10  Login with a forged CSRF token is refused
PASS  AUTH-03  Invalid email is rejected on registration
PASS  AUTH-04  Too-short password is rejected on registration
PASS  AUTH-02  Existing email cannot register again
PASS  AUTH-01a Valid registration succeeds
PASS  AUTH-01b New member is sent to complete their profile first
PASS  PROF-gate New member without a profile cannot use Discover yet
PASS  PROF-inv Profile with an empty name is rejected
PASS  PROF-ok  Valid profile saves and unlocks the site
PASS  UI-dash  /dashboard.php loads without PHP errors
PASS  UI-disc  /discover.php loads without PHP errors
PASS  UI-map   /interest-map.php loads without PHP errors
PASS  UI-saved /saved.php loads without PHP errors
PASS  UI-conn  /connections.php loads without PHP errors
PASS  UI-edit  /edit-profile.php loads without PHP errors
PASS  DISC-01  Discover shows matches
PASS  DISC-sql SQL-injection text in a filter is handled safely
PASS  DISC-xss Script text in a filter is escaped
PASS  PROF-404 Missing profile gives a not-found response
PASS  DISC-02  Profiles open from Discover and two demo members can log in
PASS  SAVE-01  Saving a profile adds it to Saved
PASS  SAVE-02  Saving again removes it
PASS  CONN-inv Request without a message is rejected
PASS  CONN-01  Valid connection request is sent
PASS  CONN-02  Recipient sees the incoming request
PASS  CONN-auth A third member cannot accept someone else's request
PASS  CONN-03  Recipient accepts and both see the connection
PASS  MSG-inv  Empty message is rejected
PASS  MSG-01   Message is delivered to the other member
PASS  MSG-api  Messages API returns the conversation as JSON for a participant
PASS  MSG-auth1 Non-participant cannot open the conversation
PASS  MSG-auth2 Non-participant cannot read it through the API
PASS  MSG-auth3 Non-participant cannot post into the conversation
PASS  MSG-auth4 Logged-out visitor cannot open a conversation
PASS  AUTH-07  After logout, member pages require login again

39/45 checks passed.
```

## Local copy laid out like the server, December 3, 2026

The same script ran against branch `feature/lin-deploy-hardening` (PR #30), served from the team folder like the class server, with a fresh database loaded from `schema.sql`, `seed.sql` and `seed_demo_users.sql`. **45 of 45 checks passed**, including all 6 deployment checks. (`config.local.php` needs the guard line added by hand; see the README.)

## Still to run before submitting

- After PR #30 is uploaded, run the script on the live site again and replace the first section above. Expected: 45 of 45.
- Interest Map editing and password reset are not covered by the script. Test them by hand with `docs/manual-tests.md`.
