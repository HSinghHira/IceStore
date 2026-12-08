#!/usr/bin/env python3
"""IceStore setup page for free-games-claimer-remaster.

Plain Python (standard library, plus the Apprise upstream already installs),
on port 7080, published as 7144. One password (made per install, shown in
the CREDENTIALS banner), then six steps on one page:

  1. Stores: each store with its own logo, on or off, and its sign-in
     (email, password, authenticator key, backup codes) and options.
  2. Browser view: upstream's noVNC, served from this page and filled in
     with the VNC password, for signing in and captchas.
  3. Schedule: hours between runs, fixed times, run on start, wait time.
  4. Notifications: Apprise URLs, Discord, which messages, Send a test.
  5. Claimed games: upstream's database (fgc.db), read only.
  6. Log: the bot's output.

Settings saved here go to /fgc/data/.icestore-settings.json and win over the
app settings (environment variables). The bot reads its settings only when it
starts, so saving restarts it through icestore-run (a request file and
SIGTERM to the bot's process group); during a claim run the restart waits
until the run ends. Store passwords, authenticator keys and backup codes
never go back to the browser: the page only learns whether one is saved.

  dashboard.py serve        the page (icestore-run keeps it running)
  dashboard.py env [KEYS]   shell lines that apply the saved settings
                            (icestore-run before each bot start; the start
                            script for WIDTH and HEIGHT)
"""

import hashlib
import hmac
import html
import json
import os
import posixpath
import re
import secrets
import shlex
import signal
import socket
import sqlite3
import sys
import threading
import time
import urllib.parse
from datetime import datetime, timedelta
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

DATA = os.environ.get("FGC_DATA", "/fgc/data")
RUN = os.environ.get("ICESTORE_RUN", "/tmp/icestore-fgc")
LIB = os.environ.get("ICESTORE_LIB", os.path.dirname(os.path.abspath(__file__)))
LOGO_DIR = os.environ.get("ICESTORE_LOGOS", os.path.join(LIB, "logos"))
NOVNC_DIR = os.environ.get("NOVNC_DIR", "/usr/share/novnc")
NOVNC_PORT = int(os.environ.get("NOVNC_PORT", "7081"))
PORT = int(os.environ.get("DASHBOARD_PORT", "7080"))

SETTINGS_FILE = f"{DATA}/.icestore-settings.json"
PASS_FILE = f"{DATA}/.icestore-password"
KEY_FILE = f"{DATA}/.icestore-session-key"
DB_FILE = f"{DATA}/fgc.db"
LOG_FILE = f"{RUN}/bot.log"
PID_FILE = f"{RUN}/bot.pid"
REQ_FILE = f"{RUN}/request"
COOKIE = "fgc_icestore"
SESSION_DAYS = 30

# ---------------------------------------------------------------------------
# What can be set on the page
# ---------------------------------------------------------------------------

AUTH_HINT = ("Where you turn on an authenticator app for this account, pick the manual / "
             "can't scan option and copy the key. Add it to your own authenticator app too.")
CODES_HINT = "Backup codes, separated by commas. Each is used once."


def f(env, label, kind="text", hint="", default=""):
    return {"env": env, "label": label, "kind": kind, "hint": hint, "default": default}


def email(prefix, what="Email"):
    return f(f"{prefix}_EMAIL", what, "email")


def pw(prefix):
    return f(f"{prefix}_PASSWORD", "Password", "secret")


def otp(prefix):
    return f(f"{prefix}_OTP_KEY", "Authenticator key", "otp", AUTH_HINT)


def codes(prefix):
    return f(f"{prefix}_OTP_CODES", "Backup codes", "secret", CODES_HINT)


# key is the name STORES takes. color is the store's own colour, behind the
# white logo. login: "own" signs in with the fields, "epic" uses Epic's
# sign-in, "browser" has nothing to fill in.
STORES = [
    {"key": "epic", "name": "Epic Games", "logo": "epic.svg", "color": "#313131", "login": "own",
     "about": "The weekly free games, the free mobile games and free add-ons.",
     "fields": [email("EG"), pw("EG"), otp("EG"), codes("EG"),
                f("EG_PARENTALPIN", "Parental controls PIN", "secret", "Only if your account has one.")],
     "options": [f("EG_MOBILE", "Claim the free mobile games", "bool", default="true"),
                 f("EG_MOBILE_PLATFORMS", "Mobile platforms", "text", "android, ios or both.", "android,ios"),
                 f("EG_CLAIM_DLC", "Claim free add-ons (DLC)", "bool", default="true")]},
    {"key": "steam", "name": "Steam", "logo": "steam.svg", "color": "#171a21", "login": "own",
     "about": "Free-to-keep games and add-ons, found in the Steam store.",
     "note": "Steam Guard: approve the first sign-in in the Steam app, or type the code in the browser view.",
     "fields": [f("STEAM_USERNAME", "Steam username"), pw("STEAM")],
     "options": [f("STEAM_CLAIM_DLC", "Claim free add-ons (DLC)", "bool", default="true"),
                 f("STEAM_SEARCH", "Search the Steam store for free games", "bool", default="true")]},
    {"key": "gog", "name": "GOG", "logo": "gog.svg", "color": "#86328a", "login": "own",
     "about": "GOG giveaways, and codes other stores found for GOG.",
     "fields": [email("GOG"), pw("GOG"), otp("GOG"), codes("GOG")],
     "options": [f("GOG_NEWSLETTER", "Keep the newsletter a claim signs you up for", "bool", default="false"),
                 f("GOG_FORCE_REDEEM", "Redeem again even when a game looks claimed", "bool", default="false")]},
    {"key": "prime", "name": "Prime Gaming", "logo": "prime.svg", "color": "#00a8e1", "login": "own",
     "about": "Games included with Amazon Prime.",
     "fields": [email("PG", "Amazon email"), pw("PG"), otp("PG")],
     "options": [f("PG_FORCE_CHECK_COLLECTED", "Check games already collected again", "bool", default="false")]},
    {"key": "legacygames", "name": "Legacy Games", "logo": "legacygames.svg", "color": "#144b9e", "login": "own",
     "about": "Redeems the Legacy Games codes Prime Gaming saved.",
     "fields": [email("LG"), pw("LG")], "options": []},
    {"key": "microsoft", "name": "Microsoft Store", "logo": "microsoft.svg", "color": "#0067b8", "login": "own",
     "about": "Free games and add-ons in the Microsoft Store.",
     "fields": [email("MS", "Microsoft account email"), pw("MS"), otp("MS")],
     "options": [f("MS_CLAIM_DLC", "Claim free add-ons (DLC)", "bool", default="true"),
                 f("MS_FORCE_REDEEM", "Redeem again even when a game looks claimed", "bool", default="false")]},
    {"key": "ubisoft", "name": "Ubisoft", "logo": "ubisoft.svg", "color": "#006ef5", "login": "own",
     "about": "Ubisoft Connect giveaways.",
     "fields": [email("UBI"), pw("UBI"), otp("UBI")], "options": []},
    {"key": "fab", "name": "Fab", "logo": "fab.svg", "color": "#0f0f12", "login": "epic",
     "about": "Free Unreal Engine assets each month.",
     "note": "Fab signs in with your Epic Games account, so it uses the Epic Games sign-in.",
     "fields": [],
     "options": [f("FAB_ACCEPT_EULA", "Accept a product's license for me", "bool", default="true")]},
    {"key": "unity", "name": "Unity Asset Store", "logo": "unity.svg", "color": "#222c37", "login": "own",
     "about": "Free Unity assets. The account needs a billing address.",
     "fields": [email("UNITY"), pw("UNITY")],
     "options": [f("UNITY_ACCEPT_TOS", "Accept Unity's terms for me", "bool", default="true")]},
    {"key": "aliexpress", "name": "AliExpress", "logo": "aliexpress.svg", "color": "#ff4747", "login": "own",
     "about": "The daily coins check-in.",
     "fields": [email("AE"), pw("AE")],
     "options": [f("AE_MIN_COINS", "Fewest coins worth collecting", "number", default="2")]},
    {"key": "itchio", "name": "itch.io", "logo": "itchio.svg", "color": "#fa5c5c", "login": "own",
     "about": "Free itch.io games GamerPower finds.",
     "fields": [email("ITCHIO"), pw("ITCHIO"), otp("ITCHIO"), codes("ITCHIO")], "options": []},
    {"key": "fanatical", "name": "Fanatical", "logo": "fanatical.png", "color": "#1d1d1f", "login": "own",
     "about": "Free Fanatical games GamerPower finds.",
     "fields": [email("FANATICAL"), pw("FANATICAL"), otp("FANATICAL")],
     "options": [f("FANATICAL_NEWSLETTER", "Keep the newsletter a claim signs you up for", "bool", default="false")]},
    {"key": "indiegala", "name": "IndieGala", "logo": "indiegala.png", "color": "#1d1d1f", "login": "own",
     "about": "Free IndieGala games GamerPower finds.",
     "fields": [email("INDIEGALA"), pw("INDIEGALA")], "options": []},
    {"key": "alienware", "name": "Alienware Arena", "logo": "alienware.svg", "color": "#541bae", "login": "browser",
     "about": "Alienware Arena keys GamerPower finds.",
     "note": "There is nothing to fill in: sign in once yourself in the browser view.",
     "fields": [], "options": []},
]
STORE_KEYS = [s["key"] for s in STORES]
# What upstream runs when STORES is empty (main.py DEFAULT_STORES).
DEFAULT_STORES = ["steam", "epic", "prime", "gog", "microsoft", "ubisoft", "aliexpress", "legacygames"]

SHARED = [f("EMAIL", "Email for every store", "email", "Used by any store that has no email of its own."),
          f("PASSWORD", "Password for every store", "secret", "Used by any store that has no password of its own.")]

SCHEDULE = [
    f("SCHEDULER_HOURS", "Hours between runs", "number", "0 turns this off, so only the fixed times are used.", "12"),
    f("SCHEDULER_FIXED_TIMES", "Fixed daily times", "text", "24-hour times, like 09:00, 21:00. Empty for none.", ""),
    f("RUN_ON_STARTUP", "Claim when the app starts", "bool", default="true"),
    f("VNC_LOGIN_TIMEOUT", "Minutes the bot waits for you to sign in", "minutes",
      "How long a sign-in or captcha waits in the browser view.", "1800"),
]
NOTIFY = [
    f("NOTIFY", "Apprise URLs", "urls",
      "One per line, like tgram://bottoken/chatid or ntfy://ntfy.sh/your-topic.", ""),
    f("DISCORD_WEBHOOK", "Discord webhook", "text", "A Discord webhook address, as well as or instead of Apprise.", ""),
    f("VNC_URL", "This page's address, for the links in messages", "text",
      "Like http://192.168.1.20:7144, so a link in a message opens this page on your phone.", ""),
    f("NOTIFY_LOGIN_REQUEST", "When the bot needs you to sign in or solve a captcha", "bool", default="true"),
    f("NOTIFY_SUMMARY", "A report after each run", "bool", default="true"),
    f("NOTIFY_CLAIM_FAILS", "Games it could not claim", "bool", default="true"),
    f("NOTIFY_ERRORS", "Errors", "bool", default="true"),
    f("NOTIFY_ALREADY_CLAIMED", "Games you already had", "bool", default="false"),
    f("NOTIFY_UPDATES", "A new release of the bot", "bool", default="true"),
    f("NOTIFY_SKIP_STORES", "Stores to keep quiet about", "text", "Separated by commas, like aliexpress,microsoft.", ""),
]
ADVANCED = [
    f("DRYRUN", "Only look for free games and report them, without claiming", "bool", default="false"),
    f("RESET_DB_GAMES", "Forget the last 7 days of claims on every start, so they are checked again", "bool",
      default="false"),
    f("DEBUG", "Detailed log", "bool", default="true"),
    f("DEBUG_SCREENSHOTS", "Send a screenshot with each failure", "bool", default="false"),
    f("WIDTH", "Browser width (pixels)", "number", "Changes when the app restarts.", "1280"),
    f("HEIGHT", "Browser height (pixels)", "number", "Changes when the app restarts.", "720"),
    f("BROWSER_TIMEZONE", "Time zone the browser shows sites", "text", "auto, off, or a name like Europe/Berlin.",
      "auto"),
]

FIELDS = {}
for _s in STORES:
    for _f in _s["fields"] + _s["options"]:
        FIELDS[_f["env"]] = _f
for _f in SHARED + SCHEDULE + NOTIFY + ADVANCED:
    FIELDS[_f["env"]] = _f
FIELDS["STORES"] = f("STORES", "Stores")
SECRET_KINDS = ("secret", "otp")

# ---------------------------------------------------------------------------
# Saved settings
# ---------------------------------------------------------------------------

_lock = threading.Lock()


def load_page():
    try:
        with open(SETTINGS_FILE, encoding="utf-8") as fh:
            data = json.load(fh)
        vals = data.get("values", {}) if isinstance(data, dict) else {}
        return {k: str(v) for k, v in vals.items() if k in FIELDS}
    except (OSError, ValueError):
        return {}


def save_page(values):
    tmp = SETTINGS_FILE + ".tmp"
    old = os.umask(0o077)
    try:
        with open(tmp, "w", encoding="utf-8") as fh:
            json.dump({"values": values}, fh, indent=1, sort_keys=True)
        os.replace(tmp, SETTINGS_FILE)
    finally:
        os.umask(old)


def effective(key, page=None):
    """(value, source): source is page, app (the app settings) or default."""
    page = load_page() if page is None else page
    if key in page:
        return page[key], "page"
    if os.environ.get(key, "") != "":
        return os.environ[key], "app"
    return FIELDS[key]["default"] if key in FIELDS else "", "default"


def enabled_stores(page=None):
    value, _ = effective("STORES", page)
    keys = [s.strip().lower() for s in value.split(",") if s.strip()]
    keys = ["legacygames" if k == "legacy" else k for k in keys]
    return keys or list(DEFAULT_STORES)


def otp_ok(value):
    import base64
    key = "".join(value.split()).upper().rstrip("=")
    try:
        base64.b32decode(key + "=" * (-len(key) % 8))
        return bool(key)
    except ValueError:
        return False


TIME_RE = re.compile(r"^([01]?\d|2[0-3]):[0-5]\d$")


def clean(key, value):
    """The value to save, or raise ValueError with a sentence for the page."""
    field = FIELDS[key]
    kind = field["kind"]
    value = str(value).strip()
    if kind == "bool":
        if value not in ("true", "false"):
            raise ValueError(f"{field['label']}: true or false.")
    elif kind == "number":
        if value and not re.fullmatch(r"\d{1,6}", value):
            raise ValueError(f"{field['label']}: type a whole number.")
    elif kind == "minutes":
        if value and not re.fullmatch(r"\d{1,6}", value):
            raise ValueError(f"{field['label']}: type a whole number of seconds.")
    elif kind == "otp":
        if value and not otp_ok(value):
            raise ValueError(f"{field['label']}: the key has only letters A-Z and numbers 2-7. Copy it again.")
        value = "".join(value.split()).upper()
    elif kind == "urls":
        value = ",".join(u.strip() for u in re.split(r"[\n,]+", value) if u.strip())
    elif key == "SCHEDULER_FIXED_TIMES":
        times = [t.strip() for t in value.split(",") if t.strip()]
        for t in times:
            if not TIME_RE.match(t):
                raise ValueError(f"Fixed daily times: {t} is not a time like 09:00.")
        value = ",".join(f"{int(t.split(':')[0]):02d}:{t.split(':')[1]}" for t in times)
    elif key == "STORES":
        keys = [k.strip() for k in value.split(",") if k.strip()]
        bad = [k for k in keys if k not in STORE_KEYS]
        if bad:
            raise ValueError(f"Unknown store: {', '.join(bad)}.")
        value = ",".join(keys)
    if "\n" in value or "\0" in value:
        raise ValueError(f"{field['label']}: one line only.")
    if len(value) > 4000:
        raise ValueError(f"{field['label']}: too long.")
    return value


def settings_payload():
    page = load_page()
    values = {}
    for key, field in FIELDS.items():
        value, source = effective(key, page)
        if field["kind"] in SECRET_KINDS:
            values[key] = {"saved": bool(value), "source": source}
        else:
            values[key] = {"value": value, "source": source}
    return {
        "stores": STORES, "shared": SHARED, "schedule": SCHEDULE, "notify": NOTIFY, "advanced": ADVANCED,
        "values": values, "enabled": enabled_stores(page),
        "tz": os.environ.get("TZ", "") or "UTC",
    }


def env_lines(only=None):
    """Shell lines that apply the saved settings: export, or unset for one removed on the page."""
    out = []
    for key, value in sorted(load_page().items()):
        if only and key not in only:
            continue
        if value == "":
            out.append(f"unset {key}")
        else:
            out.append(f"export {key}={shlex.quote(value)}")
    return "\n".join(out)

# ---------------------------------------------------------------------------
# The bot: state from its log, restarts through icestore-run
# ---------------------------------------------------------------------------

ANSI = re.compile(r"\x1b\[[0-9;?]*[ -/]*[@-~]")
NEED_RE = re.compile(r"(?:\[([^\]]+)\]\s+)?Open \S+ to finish manually \(waiting (\d+)s\)")
PREFIX_RE = re.compile(r"\]\s+(?:INFO|WARNING|ERROR|DEBUG|CRITICAL)\s+\[([^\]]+)\]")


class BotState:
    def __init__(self):
        self.running = False      # a claim run is going on
        self.need = None          # {"store", "until"} while the bot waits for someone in the browser
        self.started = None       # when icestore-run last started the bot
        self.run_started = None
        self.last_run_end = None
        self.pending = False      # settings saved during a run, applied when it ends
        self.stopped_alone = False

    def line(self, text, now):
        if "[icestore] bot starting" in text:
            self.running = False
            self.need = None
            self.started = now
            self.stopped_alone = False
        elif "[icestore] the bot stopped by itself" in text:
            self.running = False
            self.need = None
            self.stopped_alone = True
        elif "Starting claiming run" in text:
            self.running = True
            self.run_started = now
            self.need = None
        elif "Claiming run complete" in text:
            self.running = False
            self.need = None
            self.last_run_end = now
            if self.pending:
                self.pending = False
                request_bot("apply")
        else:
            m = NEED_RE.search(text)
            if m:
                self.need = {"store": m.group(1) or "", "until": now + int(m.group(2))}
                return
            if self.need and "Still waiting" not in text:
                p = PREFIX_RE.search(text)
                if p and self.need["store"] and p.group(1) == self.need["store"]:
                    self.need = None


STATE = BotState()


def follow_log():
    """Read the bot's log as it grows and keep STATE up to date; also keep the file small."""
    pos = 0
    rest = ""
    while True:
        try:
            size = os.path.getsize(LOG_FILE)
            if size < pos:
                pos, rest = 0, ""
            if size > 8 * 1024 * 1024:
                trim_log()
                continue
            if size > pos:
                with open(LOG_FILE, "rb") as fh:
                    fh.seek(pos)
                    chunk = fh.read(size - pos)
                pos = size
                text = rest + chunk.decode("utf-8", "replace")
                lines = text.split("\n")
                rest = lines.pop()
                now = time.time()
                for ln in lines:
                    STATE.line(ANSI.sub("", ln), now)
        except OSError:
            pass
        if STATE.need and STATE.need["until"] < time.time():
            STATE.need = None
        time.sleep(1)


def trim_log():
    """Keep the last 1 MB. icestore-run writes with tee -a, so cutting the file is safe."""
    try:
        with open(LOG_FILE, "rb+") as fh:
            fh.seek(-1024 * 1024, os.SEEK_END)
            tail = fh.read()
            fh.seek(0)
            fh.truncate()
            fh.write(tail)
    except OSError:
        pass


def bot_pid():
    try:
        pid = int(open(PID_FILE).read().strip())
        os.kill(pid, 0)
        return pid
    except (OSError, ValueError):
        return None


def request_bot(mode):
    """Ask icestore-run to start the bot again: apply (new settings, no run now) or run (claim now)."""
    os.makedirs(RUN, exist_ok=True)
    with open(REQ_FILE + ".tmp", "w") as fh:
        fh.write(mode)
    os.replace(REQ_FILE + ".tmp", REQ_FILE)
    pid = bot_pid()
    if pid:
        try:
            os.killpg(pid, signal.SIGTERM)
        except OSError:
            try:
                os.kill(pid, signal.SIGTERM)
            except OSError:
                pass


def next_run(page):
    """When the schedule runs next, as an ISO time, from the bot's start and the settings."""
    now = datetime.now().astimezone()
    found = []
    try:
        hours = int(effective("SCHEDULER_HOURS", page)[0] or 0)
    except ValueError:
        hours = 0
    if hours > 0 and STATE.started:
        start = datetime.fromtimestamp(STATE.started).astimezone()
        step = timedelta(hours=hours)
        n = max(1, int((now - start) / step) + 1)
        found.append(start + n * step)
    times = [t for t in effective("SCHEDULER_FIXED_TIMES", page)[0].split(",") if TIME_RE.match(t.strip())]
    if times:
        try:
            from zoneinfo import ZoneInfo
            tz = ZoneInfo(os.environ.get("SCHEDULER_TIMEZONE") or os.environ.get("TZ") or "UTC")
        except Exception:
            tz = now.tzinfo
        local = now.astimezone(tz)
        for t in times:
            hh, mm = (int(x) for x in t.strip().split(":"))
            cand = local.replace(hour=hh, minute=mm, second=0, microsecond=0)
            if cand <= local:
                cand += timedelta(days=1)
            found.append(cand)
    return min(found).isoformat() if found else None


def state_payload():
    page = load_page()
    pid = bot_pid()
    need = None
    if STATE.need:
        need = {"store": STATE.need["store"], "left": max(0, int(STATE.need["until"] - time.time()))}
    if need:
        status = "needs"
    elif STATE.running:
        status = "claiming"
    elif pid:
        status = "waiting"
    elif STATE.stopped_alone:
        status = "stopped"
    else:
        status = "starting"
    stores = enabled_stores(page)
    with_login = []
    for s in STORES:
        if s["key"] not in stores:
            continue
        if s["login"] == "own" and has_login(s, page):
            with_login.append(s["key"])
    return {
        "status": status, "need": need, "pending": STATE.pending,
        "lastRunEnd": STATE.last_run_end, "runStarted": STATE.run_started if STATE.running else None,
        "next": next_run(page) if pid else None,
        "enabled": stores, "withLogin": with_login,
        "notify": bool(effective("NOTIFY", page)[0] or effective("DISCORD_WEBHOOK", page)[0]),
        "hours": effective("SCHEDULER_HOURS", page)[0], "times": effective("SCHEDULER_FIXED_TIMES", page)[0],
    }


def has_login(store, page):
    """True when the bot has a name and a password for the store (its own, or the shared ones)."""
    name_field = next((x["env"] for x in store["fields"] if x["env"].endswith(("_EMAIL", "_USERNAME"))), None)
    pass_field = next((x["env"] for x in store["fields"] if x["env"].endswith("_PASSWORD")), None)
    if not name_field or not pass_field:
        return False
    name = effective(name_field, page)[0] or ("" if store["key"] == "steam" else effective("EMAIL", page)[0])
    password = effective(pass_field, page)[0] or effective("PASSWORD", page)[0]
    return bool(name and password)


def read_log(lines=400):
    try:
        with open(LOG_FILE, "rb") as fh:
            fh.seek(0, os.SEEK_END)
            size = fh.tell()
            fh.seek(max(0, size - 256 * 1024))
            text = fh.read().decode("utf-8", "replace")
    except OSError:
        return ""
    return "\n".join(ANSI.sub("", ln) for ln in text.split("\n")[-lines:])


def read_claims():
    if not os.path.exists(DB_FILE):
        return []
    try:
        con = sqlite3.connect(f"file:{DB_FILE}?mode=ro", uri=True, timeout=3)
        try:
            rows = con.execute(
                "SELECT store, user, title, url, status, created_at FROM claimed_games "
                "ORDER BY created_at DESC LIMIT 500").fetchall()
        finally:
            con.close()
    except sqlite3.Error:
        return []
    return [{"store": r[0], "user": r[1], "title": r[2], "url": r[3] if str(r[3] or "").startswith("http") else "",
             "status": r[4], "at": str(r[5] or "")} for r in rows]


def send_test(urls):
    import apprise
    ap = apprise.Apprise()
    added = sum(1 for u in urls if ap.add(u))
    if not added:
        raise ValueError("None of these is an address Apprise knows. Check the start, like tgram:// or ntfy://.")
    ok = ap.notify(title="Free Games Claimer",
                   body="Test message from your Free Games Claimer setup page. Notifications work.")
    if not ok:
        raise ValueError("Apprise could not send it. Check the address and the token in it.")
    return added

# ---------------------------------------------------------------------------
# Sign-in
# ---------------------------------------------------------------------------


def page_password():
    if os.environ.get("DASHBOARD_PASSWORD"):
        return os.environ["DASHBOARD_PASSWORD"]
    try:
        return open(PASS_FILE).read().strip()
    except OSError:
        return ""


def session_key():
    try:
        salt = open(KEY_FILE).read().strip()
    except OSError:
        salt = ""
    if not salt:
        salt = secrets.token_hex(32)
        old = os.umask(0o077)
        try:
            with open(KEY_FILE, "w") as fh:
                fh.write(salt)
        except OSError:
            pass
        finally:
            os.umask(old)
    # A new page password ends every session.
    return hashlib.sha256(f"{salt}:{page_password()}".encode()).digest()


def make_token():
    exp = str(int(time.time()) + SESSION_DAYS * 86400)
    return exp + "." + hmac.new(session_key(), exp.encode(), hashlib.sha256).hexdigest()


def token_ok(token):
    try:
        exp, mac = token.split(".", 1)
        if int(exp) < time.time():
            return False
    except ValueError:
        return False
    good = hmac.new(session_key(), exp.encode(), hashlib.sha256).hexdigest()
    return hmac.compare_digest(mac, good)


_fails = []

# ---------------------------------------------------------------------------
# HTTP
# ---------------------------------------------------------------------------

MIME = {".html": "text/html; charset=utf-8", ".js": "text/javascript", ".mjs": "text/javascript",
        ".css": "text/css", ".svg": "image/svg+xml", ".png": "image/png", ".ico": "image/x-icon",
        ".json": "application/json", ".woff": "font/woff", ".woff2": "font/woff2", ".ttf": "font/ttf",
        ".oga": "audio/ogg", ".ogg": "audio/ogg", ".mp3": "audio/mpeg", ".wav": "audio/wav",
        ".jpg": "image/jpeg", ".gif": "image/gif", ".txt": "text/plain; charset=utf-8"}


class Handler(BaseHTTPRequestHandler):
    server_version = "icestore"
    sys_version = ""
    rbufsize = 0  # nothing read ahead, so a WebSocket handed to noVNC starts clean
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    # -- helpers
    def send(self, code, body=b"", ctype="text/plain; charset=utf-8", headers=None):
        if isinstance(body, str):
            body = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "SAMEORIGIN")
        self.send_header("Referrer-Policy", "no-referrer")
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def json(self, code, obj):
        self.send(code, json.dumps(obj), "application/json")

    def redirect(self, to, headers=None):
        h = {"Location": to}
        h.update(headers or {})
        self.send(303, b"", headers=h)

    def signed_in(self):
        for part in self.headers.get("Cookie", "").split(";"):
            name, _, value = part.strip().partition("=")
            if name == COOKIE and token_ok(value):
                return True
        return False

    def body(self, limit=64 * 1024):
        n = int(self.headers.get("Content-Length") or 0)
        if n > limit:
            raise ValueError("Too much at once.")
        return self.rfile.read(n) if n else b""

    # -- routes
    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        url = urllib.parse.urlsplit(self.path)
        path = url.path
        if path == "/healthz":
            return self.send(200, "ok")
        if path.startswith("/logos/"):
            return self.logo(path[7:])
        if path == "/login":
            return self.send(200, login_page(False), "text/html; charset=utf-8")
        if path == "/logout":
            return self.redirect("/login", {"Set-Cookie": f"{COOKIE}=; Path=/; Max-Age=0; HttpOnly; SameSite=Strict"})
        if not self.signed_in():
            if path.startswith("/api/") or path.endswith("websockify"):
                return self.json(401, {"error": "Sign in again."})
            nxt = urllib.parse.quote(self.path, safe="")
            return self.redirect(f"/login?next={nxt}")
        if path in ("/websockify", "/vnc/websockify"):
            return self.websocket()
        if path.startswith("/vnc/"):
            return self.novnc(path[5:])
        if path == "/":
            return self.send(200, app_page(), "text/html; charset=utf-8", {
                "Content-Security-Policy": "default-src 'self'; script-src 'self' 'unsafe-inline'; "
                                           "style-src 'self' 'unsafe-inline'; img-src 'self' data:; "
                                           "frame-src 'self'; connect-src 'self'; frame-ancestors 'self'"})
        if path == "/api/state":
            return self.json(200, state_payload())
        if path == "/api/settings":
            return self.json(200, settings_payload())
        if path == "/api/log":
            return self.send(200, read_log())
        if path == "/api/claims":
            return self.json(200, {"claims": read_claims()})
        if path == "/api/vnc":
            return self.json(200, {"src": vnc_src()})
        return self.send(404, "Not found")

    def do_POST(self):
        path = urllib.parse.urlsplit(self.path).path
        if path == "/login":
            return self.login()
        if not self.signed_in():
            return self.json(401, {"error": "Sign in again."})
        # Only this page's own script sends this header, so another site cannot post here.
        if self.headers.get("X-IceStore") != "1":
            return self.json(403, {"error": "Not allowed."})
        try:
            data = json.loads(self.body() or b"{}")
            if path == "/api/settings":
                return self.json(200, self.save(data))
            if path == "/api/run":
                if STATE.running:
                    raise ValueError("A run is going on already.")
                request_bot("run")
                return self.json(200, {"ok": True})
            if path == "/api/test-notify":
                urls = [u.strip() for u in re.split(r"[\n,]+", str(data.get("urls", ""))) if u.strip()]
                hook = str(data.get("discord", "")).strip()
                if hook:
                    urls.append(hook)
                if not urls:
                    urls = [u for u in effective("NOTIFY")[0].split(",") if u.strip()]
                    if effective("DISCORD_WEBHOOK")[0]:
                        urls.append(effective("DISCORD_WEBHOOK")[0])
                if not urls:
                    raise ValueError("Add an Apprise URL or a Discord webhook first.")
                return self.json(200, {"ok": True, "sent": send_test(urls)})
        except ValueError as exc:
            return self.json(400, {"error": str(exc)})
        except Exception as exc:  # shown on the page, so people know what to look at
            return self.json(500, {"error": f"Something went wrong: {exc}"})
        return self.json(404, {"error": "Not found"})

    def save(self, data):
        sets = data.get("set") or {}
        clears = data.get("clear") or []
        if not isinstance(sets, dict) or not isinstance(clears, list):
            raise ValueError("Bad request.")
        with _lock:
            page = load_page()
            for key, value in sets.items():
                if key not in FIELDS:
                    raise ValueError(f"Unknown setting {key}.")
                if FIELDS[key]["kind"] in SECRET_KINDS and str(value) == "":
                    continue  # empty secret: keep the saved one
                page[key] = clean(key, value)
            for key in clears:
                if key not in FIELDS:
                    raise ValueError(f"Unknown setting {key}.")
                page[key] = ""  # removed: also hides the app settings' value
            hours = effective("SCHEDULER_HOURS", page)[0]
            if (hours in ("", "0")) and not effective("SCHEDULER_FIXED_TIMES", page)[0]:
                raise ValueError("Pick hours between runs or at least one fixed time, or the bot never runs again.")
            save_page(page)
        if STATE.running:
            STATE.pending = True
            return {"ok": True, "when": "after-run"}
        request_bot("apply")
        return {"ok": True, "when": "now"}

    def login(self):
        try:
            form = urllib.parse.parse_qs(self.body(4096).decode("utf-8", "replace"))
        except ValueError:
            form = {}
        given = (form.get("password") or [""])[0]
        nxt = (form.get("next") or ["/"])[0]
        if not nxt.startswith("/") or nxt.startswith("//"):
            nxt = "/"
        want = page_password()
        if want and hmac.compare_digest(given.encode(), want.encode()):
            cookie = f"{COOKIE}={make_token()}; Path=/; Max-Age={SESSION_DAYS * 86400}; HttpOnly; SameSite=Strict"
            return self.redirect(nxt, {"Set-Cookie": cookie})
        now = time.time()
        _fails[:] = [t for t in _fails if now - t < 300] + [now]
        time.sleep(min(5, len(_fails)))
        return self.send(401, login_page(True, nxt), "text/html; charset=utf-8")

    def logo(self, name):
        if not re.fullmatch(r"[a-z]+\.(svg|png)", name):
            return self.send(404, "Not found")
        try:
            data = open(os.path.join(LOGO_DIR, name), "rb").read()
        except OSError:
            return self.send(404, "Not found")
        return self.send(200, data, MIME[os.path.splitext(name)[1]], {"Cache-Control": "max-age=86400"})

    def novnc(self, rel):
        rel = posixpath.normpath(urllib.parse.unquote(rel or "vnc.html"))
        if rel.startswith(("/", "..")) or "/../" in rel or "\0" in rel:
            return self.send(404, "Not found")
        full = os.path.join(NOVNC_DIR, rel)
        if os.path.isdir(full):
            full = os.path.join(full, "index.html")
        try:
            data = open(full, "rb").read()
        except OSError:
            return self.send(404, "Not found")
        return self.send(200, data, MIME.get(os.path.splitext(full)[1].lower(), "application/octet-stream"))

    def websocket(self):
        """Hand the browser's WebSocket to websockify (noVNC) on 127.0.0.1, byte for byte."""
        if "websocket" not in self.headers.get("Upgrade", "").lower():
            return self.send(400, "WebSocket only")
        try:
            up = socket.create_connection(("127.0.0.1", NOVNC_PORT), timeout=5)
        except OSError:
            return self.send(502, "The browser view is not running yet. Wait a moment and try again.")
        up.settimeout(None)
        head = [f"GET /websockify HTTP/1.1"]
        for k, v in self.headers.items():
            if k.lower() in ("cookie", "authorization"):
                continue
            head.append(f"{k}: {v}")
        up.sendall(("\r\n".join(head) + "\r\n\r\n").encode("latin-1"))
        self.close_connection = True
        client = self.connection
        client.settimeout(None)

        def pump(src, dst):
            try:
                while True:
                    data = src.recv(65536)
                    if not data:
                        break
                    dst.sendall(data)
            except OSError:
                pass
            for s in (src, dst):
                try:
                    s.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass

        t = threading.Thread(target=pump, args=(up, client), daemon=True)
        t.start()
        pump(client, up)
        t.join(5)
        up.close()


def vnc_src():
    page = "vnc.html" if os.path.exists(os.path.join(NOVNC_DIR, "vnc.html")) else "vnc_auto.html"
    q = {"autoconnect": "true", "reconnect": "true", "resize": "scale", "path": "websockify"}
    if os.environ.get("VNC_PASSWORD"):
        q["password"] = os.environ["VNC_PASSWORD"]
    return f"/vnc/{page}?" + urllib.parse.urlencode(q)

# ---------------------------------------------------------------------------
# Pages
# ---------------------------------------------------------------------------

STYLE = r"""
:root{color-scheme:light dark;--bg:#f5f6f8;--card:#fff;--fg:#1d2330;--mut:#5b6472;--line:#e5e7eb;--field:#fff;--acc:#0b6bcb;--acc2:#eef5fd;--ok:#15803d;--okbg:#ecfdf3;--bad:#b91c1c;--warn:#b45309;--warnbg:#fffbeb;--warnline:#d97706;--dot:#eef0f3;--track:#cbd2db}
@media (prefers-color-scheme:dark){:root{--bg:#0f1218;--card:#181c24;--fg:#e6e8ec;--mut:#a3acba;--line:#2a303b;--field:#11151c;--acc:#4ea1f3;--acc2:#16263a;--ok:#4ade80;--okbg:#10261a;--bad:#f87171;--warn:#fbbf24;--warnbg:#2a2210;--warnline:#d97706;--dot:#262c36;--track:#3a4250}}
*{box-sizing:border-box}[hidden]{display:none!important}body{margin:0;font:15px/1.5 system-ui,-apple-system,Segoe UI,Roboto,sans-serif;background:var(--bg);color:var(--fg)}
main{max-width:1040px;margin:0 auto;padding:24px 20px 48px;display:flex;flex-direction:column;gap:20px}
h1{font-size:22px;margin:0}h2{font-size:19px;margin:2px 0 6px}h3{font-size:16px;margin:0}
.top{display:flex;align-items:center;gap:12px;flex-wrap:wrap}.top .sp{flex:1}
button,.btn{font:inherit;border:1px solid var(--line);background:var(--card);color:var(--fg);padding:10px 16px;border-radius:8px;cursor:pointer;text-decoration:none;min-height:44px;display:inline-flex;align-items:center;gap:8px}
button.main{background:var(--acc);border-color:var(--acc);color:#fff;font-weight:600}button:disabled{opacity:.5;cursor:default}
button.small{padding:6px 12px;min-height:36px;font-size:14px}.iconbtn{width:44px;height:44px;padding:0;justify-content:center}
.link{border:0;background:none;color:var(--acc);font-weight:600;padding:4px 0;min-height:32px}
.pill{display:inline-block;padding:2px 12px;border-radius:999px;font-weight:600;font-size:13px;border:1px solid currentColor}
.ok{color:var(--ok)}.bad{color:var(--bad)}.warn{color:var(--warn)}.mut{color:var(--mut)}
.card{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:22px}
.eyebrow{margin:0;font-size:13px;font-weight:600;letter-spacing:.05em;text-transform:uppercase;color:var(--mut)}
.lead{margin:0 0 16px;font-size:14px;color:var(--mut);max-width:70ch}
nav.steps{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px}
nav.steps a{display:flex;gap:10px;align-items:center;padding:12px;border-radius:12px;text-decoration:none;color:var(--fg);background:var(--card);border:1px solid var(--line);min-height:44px}
nav.steps a.on{border:2px solid var(--acc)}nav.steps a.need{border:2px solid var(--warnline)}
nav.steps small{display:block;font-size:12.5px;color:var(--mut)}
.dot{width:30px;height:30px;flex:none;border-radius:50%;display:grid;place-items:center;font-weight:700;font-size:14px;background:var(--dot);color:var(--mut)}
.dot.done{background:var(--ok);color:#fff}.dot.on{background:var(--acc);color:#fff}.dot.need{background:var(--warnline);color:#fff}
.needbar{display:flex;gap:14px;align-items:center;flex-wrap:wrap;padding:14px 18px;border:2px solid var(--warnline);border-radius:12px;background:var(--warnbg)}
.needbar p{margin:0;flex:1 1 260px}
.stores{display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:12px}
.store{display:flex;gap:12px;align-items:center;padding:12px;border:1px solid var(--line);border-radius:12px;background:var(--card);cursor:pointer;text-align:left;min-height:72px;width:100%}
.store:hover{border-color:var(--acc)}.store.sel{border:2px solid var(--acc);padding:11px}.store.off .logo{filter:grayscale(1);opacity:.45}
.store .nm{font-weight:600;display:block;line-height:1.3}.store .st{font-size:12.5px;display:block;line-height:1.35;margin-top:2px}.store .tx{flex:1;min-width:0}
.logo{width:46px;height:46px;flex:none;border-radius:11px;background:var(--c);display:grid;place-items:center;box-shadow:inset 0 0 0 1px rgba(255,255,255,.08)}
.logo i{width:60%;height:60%;background:#fff;-webkit-mask:var(--m) center/contain no-repeat;mask:var(--m) center/contain no-repeat}
.logo i.wide{width:88%;height:88%}.logo img{width:76%;height:76%;object-fit:contain}.logo img.px{width:70%;height:70%;max-width:32px;max-height:32px}
.logo.sm{width:26px;height:26px;border-radius:7px}.logo.lg{width:58px;height:58px;border-radius:14px}
.sw{position:relative;width:46px;height:28px;flex:none}.sw input{position:absolute;inset:0;opacity:0;margin:0;cursor:pointer;z-index:1}
.sw span{position:absolute;inset:0;border-radius:999px;background:var(--track);transition:background .15s}
.sw span::after{content:"";position:absolute;top:3px;left:3px;width:22px;height:22px;border-radius:50%;background:#fff;transition:transform .15s;box-shadow:0 1px 2px rgba(0,0,0,.3)}
.sw input:checked+span{background:var(--ok)}.sw input:checked+span::after{transform:translateX(18px)}.sw input:focus-visible+span{outline:2px solid var(--acc);outline-offset:2px}
form.box{margin-top:16px;padding:20px;border:2px solid var(--acc);border-radius:12px}
.boxhead{display:flex;gap:14px;align-items:center;margin-bottom:6px}.boxhead p{margin:2px 0 0;font-size:14px;color:var(--mut)}
label.f{display:block;margin:10px 0 4px;font-weight:600;font-size:14px}.hint{font-size:12.5px;color:var(--mut);margin:3px 0 0}
input.f,select.f,textarea.f{width:100%;font:inherit;padding:10px;border-radius:8px;border:1px solid var(--line);background:var(--field);color:var(--fg)}
textarea.f{font:13.5px/1.5 ui-monospace,Consolas,monospace;min-height:84px}
code{font:12px ui-monospace,Consolas,monospace;color:var(--mut)}
.grid2{display:grid;grid-template-columns:1fr 1fr;gap:0 16px}@media (max-width:700px){.grid2{grid-template-columns:1fr}}
.check{display:flex;gap:10px;align-items:center;min-height:40px;font-size:14.5px}.check input{width:20px;height:20px;flex:none;margin:0}
.row{display:flex;gap:10px;align-items:center;flex-wrap:wrap;margin-top:16px}
.note{margin:12px 0 0;padding:10px 14px;border-radius:10px;background:var(--acc2);font-size:14px}
.src{font-weight:400;font-size:12px;color:var(--mut);margin-left:6px}
details.more{margin-top:16px;border-top:1px solid var(--line);padding-top:10px}details.more summary{cursor:pointer;color:var(--acc);font-weight:600;min-height:32px;display:flex;align-items:center}
.vnc{position:relative;width:100%;aspect-ratio:16/9;background:#0b0d12;border-radius:12px;overflow:hidden;display:grid;place-items:center}
.vnc iframe{position:absolute;inset:0;width:100%;height:100%;border:0}
table{width:100%;border-collapse:collapse;font-size:14px}td,th{text-align:left;padding:8px;border-bottom:1px solid var(--line);vertical-align:middle}th{color:var(--mut);font-weight:600;font-size:13px}
td a{color:var(--fg)}.scroll{overflow-x:auto}.nowrap{white-space:nowrap}
.tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:12px;margin-bottom:16px}
.tile{border:1px solid var(--line);border-radius:10px;padding:12px 14px}.tile p{margin:0;font-size:13px;color:var(--mut)}.tile .v{font-size:26px;font-weight:700;color:var(--fg);font-variant-numeric:tabular-nums}
.tag{display:inline-block;padding:1px 9px;border-radius:999px;font-size:12.5px;font-weight:600;background:var(--dot);color:var(--mut)}.tag.ok{background:var(--okbg);color:var(--ok)}.tag.bad{color:var(--bad)}
pre#logbox{margin:0;background:#0f1218;color:#d6dbe4;border-radius:10px;padding:14px;font:12.5px/1.5 ui-monospace,Consolas,monospace;max-height:460px;overflow:auto;white-space:pre-wrap;word-break:break-word}
.strip{display:flex;gap:8px;justify-content:center;flex-wrap:wrap;margin:4px 0 14px}
#toast{position:fixed;left:50%;bottom:20px;transform:translateX(-50%);background:var(--fg);color:var(--bg);padding:10px 18px;border-radius:10px;font-size:14px;max-width:90vw;box-shadow:0 6px 24px rgba(0,0,0,.25)}
#toast.bad{background:var(--bad);color:#fff}
"""


def logo_html(store, size=""):
    if store["logo"].endswith(".png"):
        px = ' class="px"' if store["key"] == "indiegala" else ""
        inner = f'<img src="/logos/{store["logo"]}" alt=""{px}>'
    else:
        wide = ' class="wide"' if store["key"] in ("prime", "aliexpress") else ""  # wordmarks
        inner = f'<i{wide} style="--m:url(/logos/{store["logo"]})"></i>'
    return f'<span class="logo {size}" style="--c:{store["color"]}" aria-hidden="true">{inner}</span>'


def login_page(wrong, nxt="/"):
    strip = "".join(logo_html(s, "sm") for s in STORES)
    nxt = html.escape(nxt if isinstance(nxt, str) else "/", quote=True)
    return f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Free Games Claimer - sign in</title><style>{STYLE}</style></head><body><main style="max-width:440px">
<div class="card"><div class="strip">{strip}</div><h1>Free Games Claimer</h1>
<p class="mut">Type the password from the app's logs (the box marked CREDENTIALS).</p>
<form method="post" action="/login"><input type="hidden" name="next" id="next" value="{nxt}">
<input class="f" name="password" type="password" autofocus required autocomplete="current-password" aria-label="Password">
<p><button class="main" style="width:100%;justify-content:center">Sign in</button></p></form>
{'<p class="bad">That password is not right. Try again.</p>' if wrong else ''}
</div></main>
<script>const n=new URLSearchParams(location.search).get('next');if(n&&n.startsWith('/')&&!n.startsWith('//'))document.getElementById('next').value=n</script>
</body></html>"""


def app_page():
    return (APP_HTML.replace("%%STYLE%%", STYLE)
            .replace("%%LOGOS%%", json.dumps({s["key"]: logo_html(s) for s in STORES}))
            .replace("%%LOGOS_SM%%", json.dumps({s["key"]: logo_html(s, "sm") for s in STORES}))
            .replace("%%LOGOS_LG%%", json.dumps({s["key"]: logo_html(s, "lg") for s in STORES})))


APP_HTML = r"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Free Games Claimer</title><style>%%STYLE%%</style></head><body><main>
<header class="top"><h1>Free Games Claimer</h1><span id="state" class="pill mut">...</span><span class="sp"></span>
<button id="run" class="main">Run now</button>
<a class="btn iconbtn" href="/logout" aria-label="Sign out" title="Sign out"><svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><path d="M16 17l5-5-5-5"/><path d="M21 12H9"/></svg></a></header>

<div class="needbar" id="needbar" hidden><span id="needlogo"></span><p id="needtext"></p><button class="main" id="needgo">Open the browser view</button></div>

<nav class="steps" id="steps" aria-label="Steps"></nav>

<section class="card" data-step="stores"><p class="eyebrow">Step 1</p><h2>Stores</h2>
<p class="lead">Switch on the stores to claim from. Add a store's sign-in so the bot signs in by itself, or leave it empty and sign in once yourself in the browser view (step 2). Everything is saved on your server only.</p>
<div class="stores" id="storelist"></div>
<form class="box" id="storeform" autocomplete="off" hidden></form>
<details class="more" id="sharedbox"><summary>One email and password for every store</summary>
<p class="hint">Used by any store that has no sign-in of its own above.</p>
<form id="sharedform" autocomplete="off"><div class="grid2" id="sharedfields"></div>
<div class="row"><button class="main">Save</button></div></form></details>
</section>

<section class="card" data-step="browser" hidden><p class="eyebrow">Step 2</p><h2>Browser view</h2>
<p class="lead">This is the bot's own browser. Sign in to a store here once and it stays signed in. The bot opens a store's sign-in page when it needs you during a run; this page then says so at the top, and a message is sent if you set up notifications.</p>
<div class="vnc" id="vnc"><button class="main" id="vncgo">Show the browser</button></div>
<div class="row"><a class="btn" id="vnctab" href="#" target="_blank" rel="noopener">Open in a new tab</a><button id="vncstop" hidden>Close the browser view</button>
<span class="mut" style="font-size:14px">Nothing to see? The bot only opens pages while it claims. Press Run now.</span></div>
</section>

<section class="card" data-step="schedule" hidden><p class="eyebrow">Step 3</p><h2>Schedule</h2>
<p class="lead">When the bot looks for free games. Time zone: <b id="tz"></b> (from the app settings).</p>
<form id="schedform" autocomplete="off"><div class="grid2" id="schedfields"></div>
<details class="more"><summary>More settings</summary><div class="grid2" id="advfields"></div></details>
<div class="row"><button class="main">Save schedule</button></div></form>
</section>

<section class="card" data-step="notify" hidden><p class="eyebrow">Step 4</p><h2>Notifications</h2>
<p class="lead">Messages on your phone when the bot needs you and after each run, through <a href="https://github.com/caronc/apprise/wiki" target="_blank" rel="noopener">Apprise</a> (Telegram, Discord, ntfy, email, Pushover and 100+ more).</p>
<form id="notifyform" autocomplete="off"><div id="notifyfields"></div>
<div class="row"><button class="main">Save notifications</button><button type="button" id="testbtn">Send a test</button></div></form>
</section>

<section class="card" data-step="games" hidden><p class="eyebrow">Step 5</p><h2>Claimed games</h2>
<div class="tiles" id="gametiles"></div>
<div class="row" style="margin:0 0 10px"><label for="gamestore" class="mut" style="font-size:14px">Store</label><select class="f" id="gamestore" style="width:auto"></select></div>
<div class="scroll"><table><thead><tr><th>Game</th><th>Store</th><th>Result</th><th>Account</th><th>When</th></tr></thead><tbody id="gamerows"></tbody></table></div>
<p class="mut" id="gamenone" hidden>Nothing yet. Games show up here after the first run.</p>
</section>

<section class="card" data-step="log" hidden><p class="eyebrow">Step 6</p><h2>Log</h2>
<pre id="logbox">Loading...</pre>
<div class="row"><button id="logcopy" class="small">Copy</button><label class="check"><input type="checkbox" id="logfollow" checked> Follow new lines</label></div>
</section>
</main>
<div id="toast" role="status" hidden></div>
<script>
const LOGO = %%LOGOS%%, LOGO_SM = %%LOGOS_SM%%, LOGO_LG = %%LOGOS_LG%%
const $ = id => document.getElementById(id)
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))
let S = null, ST = null, editing = null, toastT = 0

async function req(path, method, body) {
  const o = { method: method || 'GET', headers: { 'X-IceStore': '1' } }
  if (body) { o.headers['Content-Type'] = 'application/json'; o.body = JSON.stringify(body) }
  const r = await fetch(path, o)
  if (r.status === 401) { location.href = '/login?next=' + encodeURIComponent(location.pathname + location.hash); throw new Error('Sign in again.') }
  const t = await r.text(); let d; try { d = JSON.parse(t) } catch { d = t }
  if (!r.ok) throw new Error((d && d.error) || ('Error ' + r.status))
  return d
}
function toast(msg, bad) { const t = $('toast'); t.textContent = msg; t.className = bad ? 'bad' : ''; t.hidden = false; clearTimeout(toastT); toastT = setTimeout(() => t.hidden = true, bad ? 7000 : 4000) }
const storeOf = k => S.stores.find(s => s.key === k)
const val = k => S.values[k] || {}
const SRC = { app: 'from the app settings', page: '', default: '' }

// ---- steps
const STEPS = [['stores', 'Stores'], ['browser', 'Browser view'], ['schedule', 'Schedule'], ['notify', 'Notifications'], ['games', 'Claimed games'], ['log', 'Log']]
function current() { const h = location.hash.slice(1); return STEPS.some(s => s[0] === h) ? h : 'stores' }
function showStep() {
  const cur = current()
  document.querySelectorAll('section[data-step]').forEach(s => s.hidden = s.dataset.step !== cur)
  drawSteps()
  if (cur === 'log') loadLog()
  if (cur === 'games') loadGames()
}
function drawSteps() {
  if (!S || !ST) return
  const cur = current()
  const n = ST.enabled.length
  const summary = {
    stores: [n + ' store' + (n === 1 ? '' : 's') + ' on', n > 0],
    browser: [ST.need ? 'Needs you now' : (ST.enabled.length - ST.withLogin.length) + ' to sign in here', false],
    schedule: [schedText(), true],
    notify: [ST.notify ? 'Set up' : 'Not set up', ST.notify],
    games: [gamesText || 'History', false],
    log: [{ claiming: 'Claiming now', needs: 'Waiting for you', waiting: 'Idle', stopped: 'Stopped', starting: 'Starting' }[ST.status], false]
  }
  $('steps').innerHTML = STEPS.map(([k, t], i) => {
    const need = k === 'browser' && ST.need
    const cls = k === cur ? 'on' : need ? 'need' : ''
    const dot = need ? 'need' : k === cur ? 'on' : summary[k][1] ? 'done' : ''
    return `<a href="#${k}" class="${cls}" ${k === cur ? 'aria-current="step"' : ''}><span class="dot ${dot}">${i + 1}</span><span>${t}<small>${esc(summary[k][0])}</small></span></a>`
  }).join('')
}
function schedText() {
  const h = Number(ST.hours || 0), t = (ST.times || '').split(',').filter(Boolean)
  const a = []; if (h > 0) a.push('Every ' + h + ' hour' + (h === 1 ? '' : 's')); if (t.length) a.push(t.join(', '))
  return a.join(' and ') || 'Not scheduled'
}
window.addEventListener('hashchange', showStep)

// ---- state
function ago(sec) { const m = Math.round(sec / 60); return m < 1 ? 'under a minute' : m + ' minute' + (m === 1 ? '' : 's') }
async function loadState() {
  try { ST = await req('/api/state') } catch { return }
  const p = $('state')
  const st = {
    claiming: ['Claiming now', 'pill ok'], needs: ['Needs you', 'pill warn'], stopped: ['Stopped', 'pill bad'], starting: ['Starting', 'pill mut'],
    waiting: [ST.next ? 'Next run ' + when(ST.next) : 'Waiting', 'pill mut']
  }[ST.status]
  p.textContent = st[0]; p.className = st[1]
  $('run').disabled = ST.status === 'claiming' || ST.status === 'needs'
  const bar = $('needbar')
  if (ST.need) {
    const s = S && S.stores.find(x => x.name.toLowerCase().startsWith((ST.need.store || '-').toLowerCase()) || x.key === (ST.need.store || '').toLowerCase())
    $('needlogo').innerHTML = s ? LOGO[s.key] : ''
    $('needtext').innerHTML = `<b>${esc(s ? s.name : (ST.need.store || 'A store'))} needs you.</b> Finish signing in or solve the check in the browser view. The bot waits ${ago(ST.need.left)} more.`
    bar.hidden = false
  } else bar.hidden = true
  drawSteps()
  if (S) drawStores()
}
function when(iso) {
  const d = new Date(iso), now = new Date()
  const t = d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  if (d.toDateString() === now.toDateString()) return 'at ' + t
  const tm = new Date(now); tm.setDate(now.getDate() + 1)
  if (d.toDateString() === tm.toDateString()) return 'tomorrow ' + t
  return d.toLocaleDateString([], { weekday: 'short', day: 'numeric', month: 'short' }) + ' ' + t
}
$('run').onclick = async () => {
  try { await req('/api/run', 'POST', {}); toast('Starting a claim run. Watch it in the browser view or the log.'); setTimeout(loadState, 1500) }
  catch (e) { toast(e.message, true) }
}
$('needgo').onclick = () => { location.hash = 'browser'; openVnc() }

// ---- step 1: stores
function storeStatus(s) {
  if (!ST.enabled.includes(s.key)) return ['Off', 'mut']
  if (s.login === 'epic') return ['Uses the Epic Games sign-in', ST.withLogin.includes('epic') ? 'ok' : 'mut']
  if (s.login === 'browser') return ['Sign in in the browser view', 'mut']
  return ST.withLogin.includes(s.key) ? ['Signs in by itself', 'ok'] : ['Sign in in the browser view', 'mut']
}
function drawStores() {
  $('storelist').innerHTML = S.stores.map(s => {
    const on = ST.enabled.includes(s.key), [txt, cls] = storeStatus(s)
    return `<div class="store ${on ? '' : 'off'} ${editing === s.key ? 'sel' : ''}" data-k="${s.key}" role="button" tabindex="0" aria-label="${esc(s.name)} settings">
${LOGO[s.key]}<span class="tx"><span class="nm">${esc(s.name)}</span><span class="st ${cls}">${esc(txt)}</span></span>
<label class="sw" title="Claim from ${esc(s.name)}"><input type="checkbox" data-on="${s.key}" ${on ? 'checked' : ''} aria-label="Claim from ${esc(s.name)}"><span></span></label></div>`
  }).join('')
}
$('storelist').addEventListener('click', e => {
  if (e.target.closest('.sw')) return
  const t = e.target.closest('.store'); if (t) openStore(t.dataset.k)
})
$('storelist').addEventListener('keydown', e => {
  if ((e.key === 'Enter' || e.key === ' ') && e.target.classList.contains('store')) { e.preventDefault(); openStore(e.target.dataset.k) }
})
$('storelist').addEventListener('change', async e => {
  const k = e.target.dataset.on; if (!k) return
  const set = new Set(ST.enabled); e.target.checked ? set.add(k) : set.delete(k)
  const list = S.stores.map(s => s.key).filter(x => set.has(x))
  if (!list.length) { e.target.checked = true; return toast('Keep at least one store on.', true) }
  await saveValues({ STORES: list.join(',') }, [], (e.target.checked ? 'Claiming from ' : 'Stopped claiming from ') + storeOf(k).name + '.')
})
function fieldHtml(f, prefix) {
  const v = val(f.env), id = prefix + f.env, src = SRC[v.source] ? `<span class="src">${SRC[v.source]}</span>` : ''
  const hint = f.hint ? `<p class="hint">${esc(f.hint)}</p>` : ''
  if (f.kind === 'bool') return `<div style="grid-column:1/-1"><label class="check"><input type="checkbox" id="${id}" data-env="${f.env}" ${v.value === 'true' ? 'checked' : ''}> ${esc(f.label)}${src}</label></div>`
  if (f.kind === 'secret' || f.kind === 'otp') {
    const rm = v.saved ? ` <button type="button" class="link" data-clear="${f.env}">Remove</button>` : ''
    const ph = v.saved ? (v.source === 'app' ? 'Set in the app settings (type to replace)' : 'Saved (leave empty to keep)') : ''
    const more = f.kind === 'otp' ? `<details><summary class="hint" style="cursor:pointer;color:var(--acc)">What is this?</summary><p class="hint">With the key the bot types the 6-digit code itself, so two-step sign-in needs nobody. ${esc(f.hint)}</p></details>` : hint
    return `<div><label class="f" for="${id}">${esc(f.label)}${rm}</label><input class="f" id="${id}" data-env="${f.env}" type="password" autocomplete="new-password" placeholder="${esc(ph)}" spellcheck="false">${more}</div>`
  }
  if (f.kind === 'urls') return `<div><label class="f" for="${id}">${esc(f.label)}${src}</label><textarea class="f" id="${id}" data-env="${f.env}" spellcheck="false">${esc((v.value || '').split(',').join('\n'))}</textarea>${hint}</div>`
  if (f.kind === 'minutes') return `<div><label class="f" for="${id}">${esc(f.label)}${src}</label><input class="f" id="${id}" data-env="${f.env}" data-minutes="1" type="number" min="1" max="1440" value="${Math.round(Number(v.value || f.default) / 60)}">${hint}</div>`
  const type = f.kind === 'number' ? 'number' : f.kind === 'email' ? 'email' : 'text'
  const ph = f.env === 'VNC_URL' ? 'http://192.168.1.20:7144' : f.env === 'SCHEDULER_FIXED_TIMES' ? '09:00, 21:00' : ''
  const extra = f.env === 'VNC_URL' ? `<button type="button" class="link" id="usehere">Use this page's address</button>` : ''
  const shown = f.env === 'VNC_URL' && /\[ZIMAOS-IP-ADDRESS\]/.test(v.value || '') ? '' : (v.value || '')
  return `<div><label class="f" for="${id}">${esc(f.label)}${src}</label><input class="f" id="${id}" data-env="${f.env}" type="${type}" value="${esc(shown)}" placeholder="${ph}" spellcheck="false" ${type === 'number' ? 'min="0"' : ''}>${hint}${extra}</div>`
}
function openStore(k) {
  editing = editing === k ? null : k
  drawStores()
  const box = $('storeform')
  if (!editing) { box.hidden = true; return }
  const s = storeOf(k), on = ST.enabled.includes(k)
  box.innerHTML = `<div class="boxhead">${LOGO_LG[k]}<div><h3>${esc(s.name)}</h3><p>${esc(s.about)}</p></div></div>
${s.note ? `<p class="note">${esc(s.note)}</p>` : ''}
${s.fields.length ? `<div class="grid2">${s.fields.map(f => fieldHtml(f, 'sf_')).join('')}</div>` : ''}
${s.options.length ? `<h3 style="margin-top:18px;font-size:14px">Options</h3><div class="grid2">${s.options.map(f => fieldHtml(f, 'sf_')).join('')}</div>` : ''}
<div class="row"><button class="main">${on ? 'Save' : 'Save and switch on'}</button><button type="button" id="storeclose">Close</button></div>`
  box.hidden = false
  $('storeclose').onclick = () => openStore(k)
  box.querySelector('input')?.focus()
  box.scrollIntoView({ behavior: 'smooth', block: 'nearest' })
}
function collect(form) {
  const set = {}
  form.querySelectorAll('[data-env]').forEach(el => {
    const k = el.dataset.env, v = val(k)
    if (el.type === 'checkbox') { const nv = el.checked ? 'true' : 'false'; if (nv !== v.value) set[k] = nv; return }
    if (el.type === 'password') { if (el.value) set[k] = el.value; return }
    let nv = el.value.trim()
    if (el.dataset.minutes) { nv = nv ? String(Math.round(Number(nv) * 60)) : ''; if (nv !== String(v.value)) set[k] = nv; return }
    if (el.tagName === 'TEXTAREA') nv = nv.split(/\n+/).map(x => x.trim()).filter(Boolean).join(',')
    if (nv !== (v.value || '')) set[k] = nv
  })
  return set
}
async function saveValues(set, clear, okMsg) {
  try {
    const r = await req('/api/settings', 'POST', { set, clear })
    S = await req('/api/settings'); await loadState()
    toast(okMsg + (r.when === 'after-run' ? ' Used when the current run ends.' : ' The bot restarts with it now.'))
    return true
  } catch (e) { toast(e.message, true); return false }
}
$('storeform').addEventListener('submit', async e => {
  e.preventDefault()
  const k = editing, set = collect(e.target)
  if (!ST.enabled.includes(k)) set.STORES = S.stores.map(s => s.key).filter(x => ST.enabled.includes(x) || x === k).join(',')
  if (!Object.keys(set).length) return toast('Nothing changed.')
  if (await saveValues(set, [], storeOf(k).name + ' saved.')) { editing = null; openStore(k) }
})
document.addEventListener('click', async e => {
  const k = e.target.dataset && e.target.dataset.clear; if (!k) return
  e.preventDefault()
  if (!confirm('Remove the saved ' + (S.stores.flatMap(s => s.fields).concat(S.shared).find(f => f.env === k) || { label: k }).label.toLowerCase() + '?')) return
  if (await saveValues({}, [k], 'Removed.')) { if (editing) { const x = editing; editing = null; openStore(x) } drawForms() }
})

// ---- shared sign-in, schedule, notifications
function drawForms() {
  $('sharedfields').innerHTML = S.shared.map(f => fieldHtml(f, 'sh_')).join('')
  $('schedfields').innerHTML = S.schedule.map(f => fieldHtml(f, 'sc_')).join('')
  $('advfields').innerHTML = S.advanced.map(f => fieldHtml(f, 'ad_')).join('')
  $('notifyfields').innerHTML = `<div class="grid2">${S.notify.slice(0, 2).map(f => fieldHtml(f, 'no_')).join('')}</div>
<div>${fieldHtml(S.notify[2], 'no_')}</div><h3 style="margin-top:18px;font-size:14px">Send a message about</h3>
<div class="grid2">${S.notify.slice(3, 9).map(f => fieldHtml(f, 'no_')).join('')}</div><div style="max-width:480px">${fieldHtml(S.notify[9], 'no_')}</div>`
  $('tz').textContent = S.tz
  const here = $('usehere'); if (here) here.onclick = () => { $('no_VNC_URL').value = location.origin }
}
for (const [form, msg] of [['sharedform', 'Saved.'], ['schedform', 'Schedule saved.'], ['notifyform', 'Notifications saved.']]) {
  $(form).addEventListener('submit', async e => {
    e.preventDefault()
    const set = collect(e.target)
    if (!Object.keys(set).length) return toast('Nothing changed.')
    if (await saveValues(set, [], msg)) drawForms()
  })
}
$('testbtn').onclick = async () => {
  const b = $('testbtn'); b.disabled = true
  try { const r = await req('/api/test-notify', 'POST', { urls: $('no_NOTIFY').value, discord: $('no_DISCORD_WEBHOOK').value }); toast('Sent to ' + r.sent + ' place' + (r.sent === 1 ? '' : 's') + '. Check your phone.') }
  catch (e) { toast(e.message, true) } finally { b.disabled = false }
}

// ---- step 2: browser view
async function openVnc() {
  try {
    const { src } = await req('/api/vnc')
    $('vnc').innerHTML = `<iframe src="${esc(src)}" title="The bot's browser" allow="clipboard-read; clipboard-write"></iframe>`
    $('vncstop').hidden = false
  } catch (e) { toast(e.message, true) }
}
$('vncgo').onclick = openVnc
$('vncstop').onclick = () => { $('vnc').innerHTML = '<button class="main" id="vncgo2">Show the browser</button>'; $('vncgo2').onclick = openVnc; $('vncstop').hidden = true }
$('vnctab').onclick = async e => { e.preventDefault(); const w = window.open('', '_blank'); try { const { src } = await req('/api/vnc'); w.location = src } catch (er) { w.close(); toast(er.message, true) } }

// ---- step 5: claimed games
let gamesText = '', GAMES = []
const RESULT = { claimed: ['Claimed', 'ok'], existed: ['Already had', ''], failed: ['Failed', 'bad'] }
async function loadGames() {
  try { GAMES = (await req('/api/claims')).claims } catch { return }
  const sel = $('gamestore'), keep = sel.value
  const keys = [...new Set(GAMES.map(g => g.store))]
  sel.innerHTML = '<option value="">All stores</option>' + keys.map(k => `<option value="${esc(k)}">${esc((storeOf(k) || { name: k }).name)}</option>`).join('')
  sel.value = keys.includes(keep) ? keep : ''
  drawGames()
}
function drawGames() {
  const pick = $('gamestore').value, list = GAMES.filter(g => !pick || g.store === pick)
  const claimed = GAMES.filter(g => g.status === 'claimed'), month = new Date().toISOString().slice(0, 7)
  gamesText = claimed.length + ' claimed'
  $('gametiles').innerHTML = [['Claimed', claimed.length], ['This month', claimed.filter(g => g.at.startsWith(month)).length], ['Stores', new Set(claimed.map(g => g.store)).size]]
    .map(([t, v]) => `<div class="tile"><p>${t}</p><div class="v">${v}</div></div>`).join('')
  $('gamerows').innerHTML = list.map(g => {
    const [r, c] = RESULT[g.status] || [g.status, '']
    const s = storeOf(g.store)
    const title = g.url ? `<a href="${esc(g.url)}" target="_blank" rel="noopener noreferrer">${esc(g.title)}</a>` : esc(g.title)
    return `<tr><td>${title}</td><td class="nowrap">${s ? `<span style="display:inline-flex;gap:8px;align-items:center">${LOGO_SM[s.key]}${esc(s.name)}</span>` : esc(g.store)}</td><td><span class="tag ${c}">${esc(r)}</span></td><td class="mut">${esc(g.user)}</td><td class="mut nowrap">${esc(g.at.slice(0, 16).replace('T', ' '))}</td></tr>`
  }).join('')
  $('gamenone').hidden = list.length > 0
  drawSteps()
}
$('gamestore').onchange = drawGames

// ---- step 6: log
async function loadLog() {
  if (current() !== 'log') return
  try {
    const t = await req('/api/log'), box = $('logbox')
    const atEnd = box.scrollTop + box.clientHeight >= box.scrollHeight - 30
    box.textContent = t || 'Nothing yet.'
    if ($('logfollow').checked && atEnd) box.scrollTop = box.scrollHeight
  } catch {}
}
$('logcopy').onclick = async () => { try { await navigator.clipboard.writeText($('logbox').textContent); toast('Copied.') } catch { toast('Select the text and copy it.', true) } }

// ---- start
;(async () => {
  try { S = await req('/api/settings') } catch (e) { toast(e.message, true); return }
  await loadState()
  drawForms(); drawStores(); showStep()
  if (new URLSearchParams(location.search).get('autoconnect') === 'true') { history.replaceState(null, '', '/#browser'); showStep(); openVnc() }
  loadGames()
  setInterval(loadState, 4000)
  setInterval(loadLog, 3000)
})()
</script>
</body></html>"""


def serve():
    os.makedirs(RUN, exist_ok=True)
    threading.Thread(target=follow_log, daemon=True).start()
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    server.daemon_threads = True
    print(f"[icestore] setup page listening on {PORT}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "serve"
    if cmd == "env":
        print(env_lines(set(sys.argv[2:]) or None))
    else:
        serve()
