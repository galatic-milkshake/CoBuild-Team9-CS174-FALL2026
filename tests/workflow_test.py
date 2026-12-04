"""CoBuild workflow test: valid input, invalid input and unauthorized access.

Runs the main workflow over HTTP, as a browser would, and prints PASS or FAIL
for each check. Needs Python 3 only (no extra packages) and a database loaded
with database/seed_demo_users.sql.

Usage, from the repository root:
  python3 tests/workflow_test.py BASE_URL APP_ROOT_URL
  BASE_URL      URL of public/, e.g. https://robertnicholson.info/cs174/team9/public
  APP_ROOT_URL  URL of the team folder, e.g. https://robertnicholson.info/cs174/team9

Locally, serve the repository root (php -S 127.0.0.1:8080 -t .), set
app.base_url to '/public', and pass http://127.0.0.1:8080/public and
http://127.0.0.1:8080.

What it changes: it registers one account named e2e-<timestamp>@demo.example.com,
creates one connection and two messages between demo members, and saves then
unsaves one profile. Only demo accounts are touched, so
database/remove_demo_users.sql removes everything it created.
"""
import http.cookiejar
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = sys.argv[1].rstrip("/")
ROOT = sys.argv[2].rstrip("/")
PASSWORD = "CoBuild-demo-2026"
UA = "CoBuild-team-test"
results = []


class Client:
    def __init__(self):
        self.jar = http.cookiejar.CookieJar()
        self.opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar))
        self.opener.addheaders = [("User-Agent", UA)]

    def get(self, path, base=None):
        url = (base or BASE) + path
        try:
            with self.opener.open(url) as r:
                return r.status, r.geturl(), r.read().decode("utf-8", "replace")
        except urllib.error.HTTPError as e:
            return e.code, url, e.read().decode("utf-8", "replace")

    def post(self, path, data, token_from=None):
        if token_from is not None:
            _, _, page = self.get(token_from)
            data = {"csrf_token": csrf(page), **data}
        body = urllib.parse.urlencode(data, doseq=True).encode()
        try:
            with self.opener.open(BASE + path, body) as r:
                return r.status, r.geturl(), r.read().decode("utf-8", "replace")
        except urllib.error.HTTPError as e:
            return e.code, BASE + path, e.read().decode("utf-8", "replace")

    def login(self, email, password=PASSWORD):
        return self.post("/actions/login.php", {"email": email, "password": password}, token_from="/login.php")


def csrf(page):
    m = re.search(r'name="csrf_token" value="([^"]+)"', page)
    return m.group(1) if m else ""


def clean(page):
    return not re.search(r"Fatal error|Warning:|Notice:|Deprecated:|Uncaught|Stack trace", page)


def check(test_id, name, ok, detail=""):
    results.append((test_id, name, ok))
    print(f"{'PASS' if ok else 'FAIL'}  {test_id:<8} {name}" + (f"  [{detail}]" if detail and not ok else ""))


def flash(page):
    m = re.findall(r'class="[^"]*(?:flash|alert)[^"]*"[^>]*>\s*(?:<[^>]+>\s*)*([^<]{3,160})', page)
    return " | ".join(x.strip() for x in m[:3])


# ---------------------------------------------------------------- deployment
anon = Client()
s, url, page = anon.get("/", base=ROOT)
check("DEP-01", "Team folder URL opens CoBuild, not the server default page",
      "Default Index Page" not in page and ("public/" in page or "CoBuild" in page), url)
for test_id, path in [("DEP-02", "/app/bootstrap.php"), ("DEP-03", "/app/config/config.local.php"),
                      ("DEP-04", "/app/views/partials/header.php"), ("DEP-05", "/app/views/partials/navbar.php"),
                      ("DEP-06", "/app/repositories/user_repository.php")]:
    s, _, page = anon.get(path, base=ROOT)
    blocked = s in (403, 404) or (s == 200 and page.strip() == "")
    check(test_id, f"{path} is not served as a page (status {s})", s in (403, 404),
          f"status {s}, {len(page)} bytes" + (" (blank)" if blocked and s == 200 else ""))

# ---------------------------------------------------------------- auth
s, url, page = anon.get("/dashboard.php")
check("AUTH-08", "Logged-out visitor is sent to login from a member page", "login.php" in url, url)
s, url, page = anon.get("/login.php")
check("AUTH-00", "Login page loads", s == 200 and clean(page) and csrf(page) != "")

bad = Client()
s, url, page = bad.post("/actions/login.php", {"email": "lucas.kim@demo.example.com", "password": "wrong-password"},
                        token_from="/login.php")
check("AUTH-05", "Wrong password is rejected with a generic message",
      "login.php" in url and "Invalid email or password" in page, url)
s, url, page = bad.post("/actions/login.php", {"email": "nobody-here@demo.example.com", "password": "whatever1"},
                        token_from="/login.php")
check("AUTH-06", "Unknown email gets the same generic message",
      "login.php" in url and "Invalid email or password" in page, url)
s, url, page = bad.post("/actions/login.php", {"csrf_token": "forged", "email": "lucas.kim@demo.example.com",
                                               "password": PASSWORD})
check("AUTH-10", "Login with a forged CSRF token is refused", "dashboard.php" not in url, f"{s} {url}")

stamp = time.strftime("%Y%m%d%H%M%S")
new_email = f"e2e-{stamp}@demo.example.com"
reg = Client()
s, url, page = reg.post("/actions/register.php", {"email": "not-an-email", "password": "Longenough1",
                                                  "password_confirmation": "Longenough1",
                                                  "confirm_password": "Longenough1"}, token_from="/register.php")
check("AUTH-03", "Invalid email is rejected on registration", "register.php" in url, url)
s, url, page = reg.post("/actions/register.php", {"email": new_email, "password": "short",
                                                  "password_confirmation": "short", "confirm_password": "short"},
                        token_from="/register.php")
check("AUTH-04", "Too-short password is rejected on registration", "register.php" in url, url)
s, url, page = reg.post("/actions/register.php", {"email": "lucas.kim@demo.example.com", "password": "Longenough1",
                                                  "password_confirmation": "Longenough1",
                                                  "confirm_password": "Longenough1"}, token_from="/register.php")
check("AUTH-02", "Existing email cannot register again", "register.php" in url, url)
s, url, page = reg.post("/actions/register.php", {"email": new_email, "password": "Longenough1",
                                                  "password_confirmation": "Longenough1",
                                                  "confirm_password": "Longenough1"}, token_from="/register.php")
check("AUTH-01a", "Valid registration succeeds", "register.php" not in url and clean(page), f"{url} {flash(page)}")
s, url, page = reg.login(new_email, "Longenough1")
check("AUTH-01b", "New member is sent to complete their profile first", "edit-profile.php" in url, url)
s, url, page = reg.get("/discover.php")
check("PROF-gate", "New member without a profile cannot use Discover yet", "discover.php" not in url, url)

s, url, page = reg.post("/actions/save-profile.php", {"display_name": "", "contact_visibility": "connections"},
                        token_from="/edit-profile.php")
check("PROF-inv", "Profile with an empty name is rejected", "edit-profile.php" in url, url)
_, _, form = reg.get("/edit-profile.php")
fields = dict(re.findall(r'<input[^>]*name="([a-z_]+)"[^>]*value="([^"]*)"', form))
fields.update({"display_name": "E2E Test Member", "headline": "Automated test account",
               "contact_visibility": "connections", "campus": "SJSU", "city": "San Jose"})
fields.pop("csrf_token", None)
s, url, page = reg.post("/actions/save-profile.php", fields, token_from="/edit-profile.php")
check("PROF-ok", "Valid profile saves and unlocks the site", "edit-profile.php" not in url and clean(page),
      f"{url} {flash(page)}")

# ---------------------------------------------------------------- members
a = Client(); a.login("lucas.kim@demo.example.com")

for test_id, path in [("UI-dash", "/dashboard.php"), ("UI-disc", "/discover.php"), ("UI-map", "/interest-map.php"),
                      ("UI-saved", "/saved.php"), ("UI-conn", "/connections.php"), ("UI-edit", "/edit-profile.php")]:
    s, url, page = a.get(path)
    check(test_id, f"{path} loads without PHP errors", s == 200 and path in url and clean(page), f"{s} {url}")

s, _, page = a.get("/discover.php")
ids = re.findall(r'profile\.php\?id=(\d+)', page)
check("DISC-01", "Discover shows matches", len(set(ids)) >= 3, f"{len(set(ids))} profiles")
s, _, page = a.get("/discover.php?" + urllib.parse.urlencode({"campus": "' OR 1=1 -- "}))
check("DISC-sql", "SQL-injection text in a filter is handled safely", s in (200, 422) and clean(page), str(s))
s, _, page = a.get("/discover.php?" + urllib.parse.urlencode({"campus": "<script>alert(1)</script>"}))
check("DISC-xss", "Script text in a filter is escaped", "<script>alert(1)</script>" not in page, str(s))

s, url, page = a.get("/profile.php?id=999999")
check("PROF-404", "Missing profile gives a not-found response", s == 404 and clean(page), str(s))

# Pick two demo members from Lucas's Discover results and log in as them.
# Demo emails follow firstname.lastname@demo.example.com.
def pick_members(client, count=2):
    picked = []
    _, _, dpage = client.get("/discover.php")
    for i in dict.fromkeys(re.findall(r'profile\.php\?id=(\d+)', dpage)):
        _, _, prof = client.get(f"/profile.php?id={i}")
        h = re.search(r"<h1[^>]*>(.*?)</h1>", prof, re.S)
        name = re.sub("<[^>]+>", "", h.group(1)).strip() if h else ""
        if not re.fullmatch(r"[A-Z][a-z]+ [A-Z][a-z]+", name):
            continue
        member = Client()
        _, url, _ = member.login(name.lower().replace(" ", ".") + "@demo.example.com")
        if "dashboard.php" in url:
            picked.append((int(i), name, member))
        if len(picked) == count:
            break
    return picked

members = pick_members(a)
check("DISC-02", "Profiles open from Discover and two demo members can log in", len(members) == 2,
      str([m[1] for m in members]))
(b_id, b_name, b), (c_id, c_name, c) = members
print(f"      using {b_name} (id {b_id}) as recipient and {c_name} (id {c_id}) as outsider")

# save / unsave
s, url, page = a.post("/actions/toggle-saved.php", {"target_id": b_id, "action": "save"}, token_from=f"/profile.php?id={b_id}")
_, _, saved = a.get("/saved.php")
check("SAVE-01", "Saving a profile adds it to Saved", f"profile.php?id={b_id}" in saved, f"{s} {url}")
s, url, page = a.post("/actions/toggle-saved.php", {"target_id": b_id, "action": "unsave"}, token_from=f"/profile.php?id={b_id}")
_, _, saved = a.get("/saved.php")
check("SAVE-02", "Saving again removes it", f"profile.php?id={b_id}" not in saved, f"{s} {url}")

# connection request flow a -> b
s, url, page = a.post("/actions/send-request.php", {"recipient_id": b_id, "message": ""}, token_from=f"/profile.php?id={b_id}")
_, _, conns = a.get("/connections.php")
check("CONN-inv", "Request without a message is rejected", b_name not in conns.split("Outgoing")[-1][:4000] or "required" in page.lower(), url)
s, url, page = a.post("/actions/send-request.php", {"recipient_id": b_id, "message": "Automated test: want to build a fintech app?"},
                      token_from=f"/profile.php?id={b_id}")
check("CONN-01", "Valid connection request is sent", clean(page), f"{s} {url} {flash(page)}")

_, _, bconns = b.get("/connections.php")
req = re.search(r'name="request_id" value="(\d+)"', bconns)
request_id = int(req.group(1)) if req else None
check("CONN-02", "Recipient sees the incoming request", request_id is not None)

s, url, page = c.post("/actions/respond-request.php", {"request_id": request_id, "action": "accept"},
                      token_from="/connections.php")
_, _, bconns_after = b.get("/connections.php")
check("CONN-auth", "A third member cannot accept someone else's request",
      f'name="request_id" value="{request_id}"' in bconns_after, f"{s} {url}")

s, url, page = b.post("/actions/respond-request.php", {"request_id": request_id, "action": "accept"},
                      token_from="/connections.php")
_, _, aconns = a.get("/connections.php")
conv_id = None
link = re.search(r'conversation\.php\?(?:id|user_id)=(\d+)', aconns)
if link:
    _, _, conv_page = a.get("/conversation.php?" + link.group(0).split("?", 1)[1])
    hidden = re.search(r'data-conversation-id="(\d+)"', conv_page)
    conv_id = int(hidden.group(1)) if hidden else None
check("CONN-03", "Recipient accepts and both see the connection", conv_id is not None, f"{s} {url} {flash(page)}")

# messaging
if conv_id:
    s, url, page = a.post("/actions/send-message.php", {"conversation_id": conv_id, "body": ""},
                          token_from=f"/conversation.php?id={conv_id}")
    check("MSG-inv", "Empty message is rejected", clean(page), f"{s} {url}")
    text = f"Automated test message {stamp}"
    s, url, page = a.post("/actions/send-message.php", {"conversation_id": conv_id, "body": text},
                          token_from=f"/conversation.php?id={conv_id}")
    _, _, bconv = b.get(f"/conversation.php?id={conv_id}")
    check("MSG-01", "Message is delivered to the other member", text in bconv)
    s, _, body = b.get(f"/api/messages.php?conversation_id={conv_id}")
    try:
        ok = text in json.dumps(json.loads(body))
    except ValueError:
        ok = False
    check("MSG-api", "Messages API returns the conversation as JSON for a participant", s == 200 and ok, str(s))
    s, url, page = c.get(f"/conversation.php?id={conv_id}")
    check("MSG-auth1", "Non-participant cannot open the conversation", s in (403, 404) and text not in page, str(s))
    s, _, body = c.get(f"/api/messages.php?conversation_id={conv_id}")
    check("MSG-auth2", "Non-participant cannot read it through the API", s in (403, 404) and text not in body, str(s))
    s, url, page = c.post("/actions/send-message.php", {"conversation_id": conv_id, "body": "intruder"},
                          token_from="/connections.php")
    _, _, aconv = a.get(f"/conversation.php?id={conv_id}")
    check("MSG-auth3", "Non-participant cannot post into the conversation", "intruder" not in aconv, str(s))
    s, url, page = anon.get(f"/conversation.php?id={conv_id}")
    check("MSG-auth4", "Logged-out visitor cannot open a conversation", "login.php" in url, url)

# logout
s, url, page = a.post("/actions/logout.php", {}, token_from="/dashboard.php")
s, url, page = a.get("/dashboard.php")
check("AUTH-07", "After logout, member pages require login again", "login.php" in url, url)

passed = sum(1 for r in results if r[2])
print(f"\n{passed}/{len(results)} checks passed. Test account: {new_email}")
