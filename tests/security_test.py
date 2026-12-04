"""Security test: attacks a LOCAL CoBuild copy and prints SAFE or VULN per attack.

Never run this against the shared class server. It brute-forces logins,
measures timing, and edits the database directly to set up attacks.

Setup:
  1. Create a throwaway database from database/schema.sql, seed.sql and
     seed_demo_users.sql.
  2. Serve the repository root so app/ is reachable as on the class server:
       php -S 127.0.0.1:8080 -t .     (with app.base_url set to '/public')
  3. python3 tests/security_test.py http://127.0.0.1:8080/public http://127.0.0.1:8080 DB_NAME

The script runs `mysql` to read and set up test data. Override the command with
COBUILD_TEST_MYSQL, for example: COBUILD_TEST_MYSQL="mysql -uroot -pSECRET".
Covers: security headers, session cookie and fixation, logout, deactivation,
password reset, brute force, account enumeration, SQL injection, stored and
reflected XSS, CSRF, access control, open redirects, malformed input, and
non-public files.
"""
import hashlib
import os
import shlex
import http.cookiejar
import re
import statistics
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE, ROOT, DB = sys.argv[1].rstrip("/"), sys.argv[2].rstrip("/"), sys.argv[3]
MYSQL = shlex.split(os.environ.get("COBUILD_TEST_MYSQL", "mysql -uroot")) + ["-N", "--default-character-set=utf8mb4", DB]
PW = "CoBuild-demo-2026"
findings = []


def sql(query):
    return subprocess.run(MYSQL + ["-e", query], capture_output=True, text=True).stdout.strip()


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k):
        return None


class Client:
    def __init__(self, follow=True):
        self.jar = http.cookiejar.CookieJar()
        handlers = [urllib.request.HTTPCookieProcessor(self.jar)]
        if not follow:
            handlers.append(NoRedirect())
        self.opener = urllib.request.build_opener(*handlers)

    def req(self, method, path, data=None, base=None, headers=None):
        url = (base or BASE) + path
        body = urllib.parse.urlencode(data, doseq=True).encode() if data is not None else None
        r = urllib.request.Request(url, data=body, method=method, headers=headers or {})
        try:
            with self.opener.open(r) as resp:
                return resp.status, resp.geturl(), dict(resp.headers), resp.read().decode("utf-8", "replace")
        except urllib.error.HTTPError as e:
            return e.code, url, dict(e.headers), e.read().decode("utf-8", "replace")

    def get(self, path, **k):
        return self.req("GET", path, **k)

    def post(self, path, data, token_from=None, **k):
        if token_from:
            _, _, _, page = self.get(token_from)
            m = re.search(r'name="csrf_token" value="([^"]+)"', page)
            data = {"csrf_token": m.group(1) if m else "", **data}
        return self.req("POST", path, data, **k)

    def login(self, email, password=PW):
        return self.post("/actions/login.php", {"email": email, "password": password}, token_from="/login.php")

    def cookie(self, name="cobuild_session"):
        return next((c.value for c in self.jar if c.name == name), None)


def result(category, name, vulnerable, detail=""):
    findings.append((category, name, vulnerable, detail))
    print(f"{'VULN' if vulnerable else 'SAFE'}  [{category}] {name}" + (f"  -- {detail}" if detail else ""))


def uid(email):
    return int(sql(f"SELECT id FROM users WHERE email='{email}'"))


XSS = ['<script>xss1</script>', '"><svg onload=xss2>', "'><img src=x onerror=xss3>"]
XSS_RAW = ["<script>xss1", "<svg onload=xss2", "<img src=x onerror=xss3"]


def has_raw_xss(page):
    return [m for m in XSS_RAW if m in page]


attacker_email, victim_email, third_email = ("caleb.wright@demo.example.com", "sofia.martinez@demo.example.com",
                                             "ella.fischer@demo.example.com")
private_email = "aiden.park@demo.example.com"  # contact_visibility = private
attacker_id, victim_id, third_id, private_id = map(uid, [attacker_email, victim_email, third_email, private_email])
atk, vic, third = Client(), Client(), Client()
atk.login(attacker_email); vic.login(victim_email); third.login(third_email)

# ------------------------------------------------------------------ headers
s, _, h, _ = atk.get("/dashboard.php")
hl = {k.lower(): v for k, v in h.items()}
result("Headers", "Clickjacking protection (X-Frame-Options or CSP frame-ancestors)",
       "x-frame-options" not in hl and "frame-ancestors" not in hl.get("content-security-policy", ""))
result("Headers", "Content-Security-Policy present", "content-security-policy" not in hl)
result("Headers", "X-Content-Type-Options: nosniff", hl.get("x-content-type-options", "").lower() != "nosniff")
result("Headers", "Referrer-Policy set (reset tokens live in URLs)", "referrer-policy" not in hl)
result("Headers", "PHP version hidden (X-Powered-By)", "x-powered-by" in hl, hl.get("x-powered-by", ""))

# ------------------------------------------------------------------ cookies
c = Client(follow=False)
_, _, h0, page0 = c.get("/login.php")
set_cookie = " ".join(v for k, v in h0.items() if k.lower() == "set-cookie")
_, _, _, p = Client().get("/login.php")
raw = urllib.request.urlopen(BASE + "/login.php")
sc = raw.headers.get_all("Set-Cookie") or []
sc_text = "; ".join(sc).lower()
result("Session", "Session cookie is HttpOnly", "httponly" not in sc_text, sc_text[:120])
result("Session", "Session cookie has SameSite", "samesite" not in sc_text)
result("Session", "Session cookie limited to the app path (shared domain with other teams)",
       "path=/;" in sc_text + ";" or "path=/ " in sc_text or sc_text.endswith("path=/"), sc_text[:160])

# session fixation: plant an ID on the app's cookie path, log in, then check the planted ID is not logged in
app_path = urllib.parse.urlparse(BASE).path.rstrip("/") + "/"
host = urllib.parse.urlparse(BASE).hostname
fixed_id = "attackerfixed1234567890abcdef"


def planted():
    cl = Client()
    cl.jar.set_cookie(http.cookiejar.Cookie(0, "cobuild_session", fixed_id, None, False, host, False, False,
                                            app_path, True, False, None, False, None, None, {}))
    return cl


planted().login(victim_email)
_, url, _, _ = planted().get("/dashboard.php")
result("Session", "Session fixation (a planted session ID becomes logged in)", "dashboard.php" in url)

# logout invalidates the old session ID
lo = Client(); lo.login(victim_email); old = lo.cookie()
lo.post("/actions/logout.php", {}, token_from="/dashboard.php")
replay = Client()
replay.jar.set_cookie(http.cookiejar.Cookie(0, "cobuild_session", old, None, False, host, False, False,
                                            app_path, True, False, None, False, None, None, {}))
_, url, _, _ = replay.get("/dashboard.php")
result("Session", "Old session ID still works after logout", "dashboard.php" in url)

# deactivated account keeps an existing session
deact = Client(); deact.login(third_email)
sql(f"UPDATE users SET is_active=0 WHERE id={third_id}")
_, url, _, _ = deact.get("/dashboard.php")
result("Session", "Deactivated account keeps working in an existing session", "dashboard.php" in url, url)
_, url, _, _ = Client().login(third_email)
result("Auth", "Deactivated account can log in", "dashboard.php" in url)
sql(f"UPDATE users SET is_active=1 WHERE id={third_id}")

# password reset keeps other sessions alive
reset_user = "amelia.lopez@demo.example.com"; reset_id = uid(reset_user)
stolen = Client(); stolen.login(reset_user)
token = "attacktesttoken0123456789"
sql(f"INSERT INTO password_reset_tokens (user_id, token_hash, expires_at) VALUES ({reset_id}, "
    f"'{hashlib.sha256(token.encode()).hexdigest()}', DATE_ADD(NOW(), INTERVAL 1 HOUR))")
r = Client()
r.post("/actions/reset-password.php", {"token": token, "password": "NewPassword-123", "password_confirmation": "NewPassword-123"},
       token_from=f"/reset-password.php?token={token}")
_, url, _, _ = Client().login(reset_user, "NewPassword-123")
reset_worked = "dashboard.php" in url
_, url, _, _ = stolen.get("/dashboard.php")
result("Session", "Sessions opened before a password reset keep working", reset_worked and "dashboard.php" in url,
       f"reset worked={reset_worked}")
_, url, _, _ = r.post("/actions/reset-password.php", {"token": token, "password": "Another-Pass-1",
                                                       "password_confirmation": "Another-Pass-1"},
                      token_from="/login.php")
_, url2, _, _ = Client().login(reset_user, "Another-Pass-1")
result("Reset", "Reset token can be reused", "dashboard.php" in url2)
_, _, _, page = Client().get("/reset-password.php?token=%22%3E%3Cscript%3Exss1%3C/script%3E")
result("Reset", "Reset page reflects the token unescaped", bool(has_raw_xss(page)))
s, _, _, page = Client().post("/actions/request-password-reset.php",
                              {"email": "nobody@demo.example.com\r\nBcc: evil@example.org"}, token_from="/forgot-password.php")
result("Reset", "Header injection through the reset email field (500 or error)", s >= 500, str(s))

# ------------------------------------------------------------------ brute force and enumeration
bf = Client()
for i in range(30):
    bf.login(victim_email, f"wrong-{i}")
_, url, _, _ = bf.login(victim_email)
result("Auth", "No lockout after 30 wrong passwords (brute force possible)", "dashboard.php" in url)


def timed_login(email):
    cl = Client(); _, _, _, page = cl.get("/login.php")
    tok = re.search(r'name="csrf_token" value="([^"]+)"', page).group(1)
    t = time.perf_counter(); cl.req("POST", "/actions/login.php", {"csrf_token": tok, "email": email, "password": "x" * 12})
    return time.perf_counter() - t


sql("DELETE FROM security_attempts")  # start the timing test with no rate-limit history
known_emails = sql("SELECT email FROM users WHERE email LIKE '%@demo.example.com' ORDER BY id LIMIT 8").split()
known = [timed_login(e) for e in known_emails]
unknown = [timed_login(f"nobody{i}@demo.example.com") for i in range(8)]
diff = statistics.median(known) - statistics.median(unknown)
result("Auth", "Login timing reveals which emails have accounts", diff > 0.05,
       f"known {statistics.median(known)*1000:.0f} ms vs unknown {statistics.median(unknown)*1000:.0f} ms")
_, _, _, page = Client().post("/actions/register.php", {"email": victim_email, "password": "Longenough-1",
                                                        "password_confirmation": "Longenough-1"}, token_from="/register.php")
result("Auth", "Registration says the email is already registered (enumeration)", "already exists" in page)

# ------------------------------------------------------------------ SQL injection
sqli_found = []
for payload in ["' OR '1'='1' -- ", "admin'#", "' UNION SELECT 1,2,3,4,5,6,7 -- ", "x' AND SLEEP(2) -- "]:
    t = time.perf_counter(); _, url, _, page = Client().login(payload, "anything")
    if "dashboard.php" in url or time.perf_counter() - t > 1.8 or "SQLSTATE" in page:
        sqli_found.append(("login", payload))
for path in ["/profile.php?id=1%20OR%201=1", "/profile.php?id=1%27", "/conversation.php?user_id=1%20OR%201=1",
             "/api/messages.php?conversation_id=1%20OR%201=1", "/discover.php?location=%25%27%20OR%20SLEEP(2)--%20",
             "/discover.php?skill=1%20OR%201=1", "/discover.php?category=tech%27--", "/discover.php?more%5B0%5D=2%27",
             "/interest-map.php?card=0%27", "/discover.php?page=1%20OR%20SLEEP(2)"]:
    t = time.perf_counter(); s, _, _, page = atk.get(path)
    if time.perf_counter() - t > 1.8 or "SQLSTATE" in page or "syntax" in page.lower() or s >= 500:
        sqli_found.append((path, s))
result("SQLi", "SQL injection in login, IDs, filters and API (error, time or bypass)", bool(sqli_found), str(sqli_found))

# ------------------------------------------------------------------ stored XSS
profile_payload = {"display_name": "Caleb " + XSS[0], "headline": XSS[1], "background": XSS[2], "mission": XSS[0],
                   "vision": XSS[1], "availability": XSS[2], "working_preferences": XSS[0], "campus": XSS[1],
                   "city": XSS[2], "contact_email": "", "contact_link": "", "contact_visibility": "public"}
atk.post("/actions/save-profile.php", profile_payload, token_from="/edit-profile.php")
atk.post("/actions/save-interest-map.php", {
    "interest_cards[0][interest]": "Fintech" + XSS[1][:20], "interest_cards[0][tags][]": [XSS[0][:39], XSS[2][:39]],
    "interest_cards[0][custom_offered_skills][]": [XSS[1][:49]], "interest_cards[0][working_preferences]": XSS[2],
    "interest_cards[0][availability]": XSS[0]}, token_from="/interest-map.php")
atk.post("/actions/send-request.php", {"recipient_id": victim_id, "message": "Hi " + XSS[0] + XSS[1] + XSS[2]},
         token_from=f"/profile.php?id={victim_id}")
xss_hits = []
for path in ["/dashboard.php", "/connections.php", f"/profile.php?id={attacker_id}", "/discover.php",
             "/discover.php?category=business", "/saved.php"]:
    _, _, _, page = vic.get(path)
    if has_raw_xss(page):
        xss_hits.append((path, has_raw_xss(page)))
_, _, _, vconns = vic.get("/connections.php")
req_id = re.search(r'name="request_id"\s+value="(\d+)"', vconns)
if req_id:
    vic.post("/actions/respond-request.php", {"request_id": req_id.group(1), "action": "accept"}, token_from="/connections.php")
_, _, _, conv = atk.get(f"/conversation.php?user_id={victim_id}")
conv_id = re.search(r'data-conversation-id="(\d+)"', conv)
if conv_id:
    atk.post("/actions/send-message.php", {"conversation_id": conv_id.group(1), "body": " ".join(XSS)},
             token_from=f"/conversation.php?id={conv_id.group(1)}")
    for path in [f"/conversation.php?id={conv_id.group(1)}", "/dashboard.php", "/connections.php"]:
        _, _, _, page = vic.get(path)
        if has_raw_xss(page):
            xss_hits.append((path, has_raw_xss(page)))
    s, _, h, body = vic.get(f"/api/messages.php?conversation_id={conv_id.group(1)}")
    ctype = {k.lower(): v for k, v in h.items()}.get("content-type", "")
    if "json" not in ctype:
        xss_hits.append(("api content-type", ctype))
result("XSS", "Stored XSS through profile, Interest Map, request note and messages", bool(xss_hits), str(xss_hits))
for link in ["javascript:alert(1)", "JaVaScRiPt:alert(1)", "javascript://example.com/%0Aalert(1)",
             "data:text/html,<script>alert(1)</script>", "https://example.com/\"onmouseover=\"alert(1)"]:
    atk.post("/actions/save-profile.php", {**profile_payload, "display_name": "Caleb", "contact_link": link},
             token_from="/edit-profile.php")
    stored = sql(f"SELECT IFNULL(contact_link, '') FROM profiles WHERE user_id={attacker_id}")
    if stored and not stored.lower().startswith(("http://", "https://")):
        xss_hits.append(("contact_link stored", stored))
    _, _, _, page = vic.get(f"/profile.php?id={attacker_id}")
    if re.search(r'href="\s*(javascript|data):', page, re.I) or 'onmouseover="alert' in page:
        xss_hits.append(("contact_link rendered", link))
result("XSS", "javascript:/data: links or attribute breakout in contact link", any("contact_link" in str(x) for x in xss_hits))
reflected = []
for path in ["/discover.php?location=%3Cscript%3Exss1%3C/script%3E", "/discover.php?category=%22%3E%3Csvg%20onload=xss2%3E",
             "/interest-map.php?card=%3Cscript%3Exss1", "/profile.php?id=%3Cscript%3Exss1%3C/script%3E",
             "/conversation.php?id=%3Cscript%3Exss1%3C/script%3E", "/login.php?email=%3Cscript%3Exss1%3C/script%3E"]:
    _, _, _, page = atk.get(path)
    if has_raw_xss(page):
        reflected.append(path)
result("XSS", "Reflected XSS through URL parameters", bool(reflected), str(reflected))

# ------------------------------------------------------------------ CSRF
csrf_bad = []
for action, data in [("/actions/save-profile.php", {"display_name": "CSRF changed", "contact_visibility": "public"}),
                     ("/actions/send-request.php", {"recipient_id": third_id, "message": "csrf"}),
                     ("/actions/toggle-saved.php", {"target_id": third_id, "action": "save"}),
                     ("/actions/send-message.php", {"conversation_id": conv_id.group(1) if conv_id else 1, "body": "csrf msg"}),
                     ("/actions/save-interest-map.php", {"interest_cards[0][interest]": "csrfcard"}),
                     ("/actions/respond-request.php", {"request_id": 1, "action": "cancel"}),
                     ("/actions/logout.php", {})]:
    for token in (None, "forged"):
        d = dict(data) if token is None else {"csrf_token": token, **data}
        s, _, _, _ = vic.req("POST", action, d)
        if s != 403:
            csrf_bad.append((action, token, s))
result("CSRF", "State-changing actions accept requests without a valid token", bool(csrf_bad), str(csrf_bad))
s, _, _, _ = vic.get("/actions/logout.php")
result("CSRF", "Actions run on GET", s not in (403, 405), str(s))

# ------------------------------------------------------------------ access control (IDOR)
idor = []
_, _, _, page = atk.get(f"/profile.php?id={private_id}")
if private_email in page:
    idor.append("private contact email visible to a stranger")
conn_only = sql("SELECT u.email, u.id FROM users u JOIN profiles p ON p.user_id=u.id WHERE p.contact_visibility='connections' "
                "AND p.contact_email IS NOT NULL AND u.email LIKE '%demo.example.com' LIMIT 1").split("\t")
_, _, _, page = atk.get(f"/profile.php?id={conn_only[1]}")
if conn_only[0] in page:
    idor.append("connections-only contact visible to a stranger")
for path in ["/discover.php", "/discover.php?category=tech", "/discover.php?category=business"]:
    _, _, _, page = atk.get(path)
    if private_email in page:
        idor.append(f"private contact in {path}")
before = sql(f"SELECT display_name FROM profiles WHERE user_id={victim_id}")
atk.post("/actions/save-profile.php", {**profile_payload, "display_name": "Hijacked", "user_id": victim_id},
         token_from="/edit-profile.php")
if sql(f"SELECT display_name FROM profiles WHERE user_id={victim_id}") != before:
    idor.append("mass assignment: user_id in profile form edits another user")
atk.post("/actions/toggle-saved.php", {"target_id": attacker_id, "action": "save"}, token_from="/dashboard.php")
if sql(f"SELECT COUNT(*) FROM saved_profiles WHERE saver_user_id={attacker_id} AND target_user_id={attacker_id}") != "0":
    idor.append("can save own profile")
atk.post("/actions/send-request.php", {"recipient_id": attacker_id, "message": "self"}, token_from="/dashboard.php")
if sql(f"SELECT COUNT(*) FROM connection_requests WHERE requester_user_id={attacker_id} AND recipient_user_id={attacker_id}") != "0":
    idor.append("can request self")
# a pending request from victim to third; attacker tries to cancel/accept/decline it
vic.post("/actions/send-request.php", {"recipient_id": third_id, "message": "pending test"}, token_from="/dashboard.php")
pending = sql(f"SELECT id FROM connection_requests WHERE requester_user_id={victim_id} AND recipient_user_id={third_id}")
for action in ("accept", "decline", "cancel"):
    atk.post("/actions/respond-request.php", {"request_id": pending, "action": action}, token_from="/connections.php")
status = sql(f"SELECT status FROM connection_requests WHERE id={pending}")
if status != "pending":
    idor.append(f"outsider changed someone else's request to {status}")
# requester accepting their own request
vic.post("/actions/respond-request.php", {"request_id": pending, "action": "accept"}, token_from="/connections.php")
if sql(f"SELECT status FROM connection_requests WHERE id={pending}") == "accepted":
    idor.append("requester accepted their own request")
s, _, _, page = third.get(f"/conversation.php?user_id={attacker_id}")
if s == 200 and "data-conversation-id" in page:
    idor.append("opened a conversation without a connection")
if conv_id:
    s, _, _, body = third.get(f"/api/messages.php?conversation_id={conv_id.group(1)}")
    if s == 200:
        idor.append("read another pair's messages through the API")
    third.post("/actions/send-message.php", {"conversation_id": conv_id.group(1), "body": "intruder-msg"},
               token_from="/dashboard.php")
    if sql("SELECT COUNT(*) FROM messages WHERE body='intruder-msg'") != "0":
        idor.append("posted into another pair's conversation")
result("Access", "Access-control / IDOR attacks", bool(idor), str(idor))

# ------------------------------------------------------------------ open redirect
nr = Client(follow=False)
nr.jar = atk.jar; nr.opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(atk.jar), NoRedirect())
redirects = []
for action, data in [("/actions/respond-request.php", {"request_id": 1, "action": "cancel", "return_to": "https://evil.example"}),
                     ("/actions/toggle-saved.php", {"target_id": third_id, "action": "save", "return_page": "//evil.example"})]:
    s, _, h, _ = nr.post(action, data, token_from="/dashboard.php")
    loc = {k.lower(): v for k, v in h.items()}.get("location", "")
    if "evil" in loc:
        redirects.append(loc)
result("Redirect", "Open redirect through return parameters", bool(redirects), str(redirects))

# ------------------------------------------------------------------ malformed input / robustness
broken = []
cases = [("/actions/login.php", {"email[]": "x", "password[]": "y"}, "/login.php"),
         ("/actions/register.php", {"email[]": "x", "password": "y", "password_confirmation": "y"}, "/register.php"),
         ("/actions/save-profile.php", {"display_name[]": "x", "contact_visibility[]": "public"}, "/edit-profile.php"),
         ("/actions/send-request.php", {"recipient_id[]": 1, "message[]": "x"}, "/dashboard.php"),
         ("/actions/toggle-saved.php", {"target_id[]": 1, "action[]": "save"}, "/dashboard.php"),
         ("/actions/respond-request.php", {"request_id[]": 1, "action[]": "accept"}, "/dashboard.php"),
         ("/actions/send-message.php", {"conversation_id[]": 1, "body[]": "x"}, "/dashboard.php"),
         ("/actions/save-interest-map.php", {"interest_cards": "notanarray"}, "/interest-map.php"),
         ("/actions/save-interest-map.php", {"interest_cards[0]": "string"}, "/interest-map.php"),
         ("/actions/save-interest-map.php", {"interest_cards[0][tags]": "string", "interest_cards[0][interest]": "x"}, "/interest-map.php"),
         ("/actions/save-interest-map.php", {"interest_cards[0][interest][]": "x"}, "/interest-map.php"),
         ("/actions/save-interest-map.php", {"interest_cards[0][offered_skills][0][]": "1", "interest_cards[0][interest]": "x"}, "/interest-map.php"),
         ("/actions/save-interest-map.php", {"card_index[]": "0"}, "/interest-map.php"),
         ("/actions/request-password-reset.php", {"email[]": "x"}, "/forgot-password.php"),
         ("/actions/reset-password.php", {"token[]": "x", "password[]": "y"}, "/login.php"),
         ("/actions/send-message.php", {"conversation_id": conv_id.group(1) if conv_id else 1, "body": "A" * 200000}, "/dashboard.php"),
         ("/actions/save-profile.php", {"display_name": "\xff\xfe bad utf8", "contact_visibility": "public"}, "/edit-profile.php")]
for action, data, tok in cases:
    s, url, _, page = atk.post(action, data, token_from=tok)
    if s >= 500 or re.search(r"Fatal error|Uncaught|Warning:", page):
        broken.append((action, list(data)[0], s))
for path in ["/profile.php?id[]=1", "/profile.php?id=-1", "/profile.php?id=99999999999999999999", "/conversation.php?id[]=1",
             "/conversation.php?user_id[]=1", "/api/messages.php?conversation_id[]=1", "/discover.php?location[]=x",
             "/discover.php?page[]=1", "/discover.php?more=1", "/discover.php?more[a][b]=1", "/discover.php?category[]=x",
             "/interest-map.php?card[]=1", "/interest-map.php?card=99999999999999999999", "/reset-password.php?token[]=x",
             "/discover.php?skill[]=1", "/discover.php?category_page[]=1"]:
    s, _, _, page = atk.get(path)
    if s >= 500 or re.search(r"Fatal error|Uncaught|Warning:", page):
        broken.append((path, s))
result("Input", "Malformed input (arrays, huge, invalid UTF-8, overflow) causes server errors", bool(broken), str(broken))

# ------------------------------------------------------------------ files
exposed = []
_, _, _, root_page = Client().get("/", base=ROOT)
for path in ["/app/config/config.local.php", "/app/bootstrap.php", "/app/views/partials/navbar.php", "/.git/HEAD",
             "/database/schema.sql", "/README.md", "/app/config/config.example.php"]:
    s, _, _, page = Client().get(path, base=ROOT)
    if (s == 200 and page != root_page) or s >= 500:
        exposed.append((path, s, len(page)))
result("Files", "Non-public files reachable from a browser", bool(exposed), str(exposed))

print("\nVULNERABLE:", sum(1 for f in findings if f[2]), "of", len(findings))
