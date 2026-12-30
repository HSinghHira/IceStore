#!/usr/bin/env python3
"""Weekly IceWork report: new apps, image updates, issues and PRs for one week.

Reads and writes only the `reports` branch (weekly/), never main.
  python3 scripts/weekly_report.py --dry-run --since 2026-11-22   # print, write nothing
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

import yaml

NZ = ZoneInfo("Pacific/Auckland")
MAIN, REPORTS = "origin/main", "origin/reports"
ICESTORE, ICEDASH = "HSinghHira/IceStore", "HSinghHira/IceDash"
FORUM, FORUM_TOPIC = "https://community.zimaspace.com", 9736   # IceStore Weekly Digest
FORUM_USER = "IceBot"
FORUM_MAX = 30000   # the forum refuses a post over 32000 characters; keep some room
COMPOSE = re.compile(r"^Apps/([^/]+)/docker-compose\.yml$")
BOT = ["-c", "user.name=github-actions[bot]",
       "-c", "user.email=41898282+github-actions[bot]@users.noreply.github.com"]


def log(msg):
    print(f"[weekly-report] {msg}", file=sys.stderr)


def run(*cmd, env=None, check=True, cwd=None):
    # cmd is an argument list run without a shell, and every caller passes fixed git/gh
    # commands, so there is nothing to inject into.
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, cwd=cwd, encoding="utf-8")  # nosemgrep: python.lang.security.audit.dangerous-subprocess-use-audit
    if check and r.returncode:
        raise RuntimeError(f"{' '.join(cmd)} failed: {r.stderr.strip()}")
    return r


def git(*args, check=True):
    return run("git", *args, check=check)


def utc(dt):
    return dt.astimezone(timezone.utc).replace(microsecond=0)


def iso(dt):
    return utc(dt).strftime("%Y-%m-%dT%H:%M:%SZ")


def parse_since(s):
    """An ISO date or datetime; without a zone it is Auckland time."""
    dt = datetime.fromisoformat(s.replace("Z", "+00:00"))
    return dt if dt.tzinfo else dt.replace(tzinfo=NZ)


def day(when):
    """Auckland calendar date of a datetime or ISO string."""
    return (parse_since(when) if isinstance(when, str) else when).astimezone(NZ).date()


def date_range(start, end):
    """22–28 Nov 2026: the days from start up to the day before the run (Auckland)."""
    a = start.astimezone(NZ).date()
    b = max(a, (end.astimezone(NZ) - timedelta(days=1)).date())
    if (a.year, a.month) == (b.year, b.month):
        return f"{a.day}–{b.day} {b:%b %Y}" if a != b else f"{b.day} {b:%b %Y}"
    if a.year == b.year:
        return f"{a.day} {a:%b}–{b.day} {b:%b %Y}"
    return f"{a.day} {a:%b %Y}–{b.day} {b:%b %Y}"


# ---- git: apps on main ------------------------------------------------------

def commit_at(when):
    """Last main commit at or before `when`, or None if main is younger."""
    out = git("rev-list", "-1", "--first-parent", f"--before={iso(when)}", MAIN).stdout.strip()
    return out or None


def apps_at(commit):
    if not commit:
        return set()
    files = git("ls-tree", "-r", "--name-only", commit, "Apps/").stdout.split()
    return {m.group(1) for f in files if (m := COMPOSE.match(f))}


def compose_at(commit, app):
    raw = git("show", f"{commit}:Apps/{app}/docker-compose.yml").stdout
    return yaml.safe_load(raw) or {}


def images(compose):
    return sorted(str(s.get("image")) for s in (compose.get("services") or {}).values()
                  if isinstance(s, dict) and s.get("image"))


def en_us(v):
    """x-casaos strings are {en_us: text}; the checker reads the en_US key."""
    if isinstance(v, dict):
        v = v.get("en_US") or v.get("en_us")
    return " ".join(str(v).split()) if v else ""  # one line: a line break would split the forum list


def new_apps(start_c, end_c, before, after):
    rng = f"{start_c}..{end_c}" if start_c else end_c
    out = git("log", rng, "--diff-filter=A", "--name-only", "--format=", "--", "Apps/").stdout
    added = {m.group(1) for f in out.split() if (m := COMPOSE.match(f))}
    apps = []
    for app in sorted(added & after - before):  # still there at end, not there at start
        meta = compose_at(end_c, app).get("x-casaos") or {}
        title, tagline = en_us(meta.get("title")), en_us(meta.get("tagline"))
        if not title:
            log(f"{app}: no x-casaos title.en_US, using the folder name")
        if not tagline:
            log(f"{app}: no x-casaos tagline.en_US, using the folder name")
        apps.append({"folder": app, "title": title or app, "tagline": tagline or app})
    return sorted(apps, key=lambda a: a["title"].casefold())


def image_updates(start_c, end_c, before, after):
    changed = []
    for app in sorted(before & after):
        try:
            if images(compose_at(start_c, app)) != images(compose_at(end_c, app)):
                changed.append(app)
        except yaml.YAMLError as e:
            log(f"{app}: compose does not parse ({e.__class__.__name__}), skipped")
    return changed


# ---- GitHub: issues and PRs -------------------------------------------------

def gh_count(query, token):
    env = dict(os.environ, GH_TOKEN=token) if token else None
    r = run("gh", "api", "-X", "GET", "search/issues", "-f", f"q={query}",
            "-f", "per_page=1", "--jq", ".total_count", env=env)
    return int(r.stdout.strip())


def can_read(repo, token=None):
    """True/False for 200 vs 404/403; any other failure (outage, rate limit) stops the run."""
    env = dict(os.environ, GH_TOKEN=token) if token else None
    r = run("gh", "api", f"repos/{repo}", "--silent", check=False, env=env)
    if r.returncode and not re.search(r"HTTP 40[34]", r.stderr):
        raise RuntimeError(f"gh api repos/{repo} failed: {r.stderr.strip()}")
    return r.returncode == 0


def repo_token(repo):
    """Token that can read `repo`: the default one, else ICEDASH_READ_TOKEN. False = no access."""
    if can_read(repo):
        return None
    alt = os.environ.get("ICEDASH_READ_TOKEN")
    if alt and can_read(repo, alt):
        return alt
    log(f"{repo}: cannot read it (404/403), writing n/a")
    return False


def tracker(repo, start, end, optional=False):
    token = repo_token(repo) if optional else None
    if token is False:
        return {k: "n/a" for k in ("issues_pending", "issues_resolved", "prs_pending", "prs_resolved")}
    window = f"closed:{iso(start)}..{iso(end)}"
    q = lambda kind, extra: gh_count(f"repo:{repo} is:{kind} {extra}", token)
    return {
        "issues_pending": q("issue", "is:open"),
        "issues_resolved": q("issue", f"is:closed {window}"),
        "prs_pending": q("pr", "is:open"),
        "prs_resolved": q("pr", f"is:closed {window}"),  # merged PRs are closed too
    }


# ---- output -----------------------------------------------------------------

def sentence(text):
    return text.rstrip().rstrip(".").rstrip() + "."


# Words like "transfer.sh" or "Node.js" look like hosts to the forum's linkifier, and it
# refuses a post that links a blocked host (HTTP 422 "cannot post a link to that host").
# Code spans are never linkified.
HOSTLIKE = re.compile(r"(?<![`\w.])([A-Za-z0-9][\w-]*(?:\.[A-Za-z][\w-]+)+)(?![`\w])")


def nolink(s):
    return HOSTLIKE.sub(r"`\1`", s)


def render(rng, n_new, n_img, apps, store, dash):
    report = "\n".join([
        f"IceWork weekly ({rng})",
        f"New Apps added: {n_new}",
        f"Image Updates: {n_img}",
        f"IceStore Issues: {store['issues_pending']} Pending, {store['issues_resolved']} Resolved",
        f"IceDash Issues: {dash['issues_pending']} Pending, {dash['issues_resolved']} Resolved",
        f"IceStore Pull Requests: {store['prs_pending']} Pending, {store['prs_resolved']} Resolved",
        f"IceDash Pull Requests: {dash['prs_pending']} Pending, {dash['prs_resolved']} Resolved",
    ]) + "\n"
    if not n_new and not n_img:
        return report, "NO POST\n"
    parts = [
        "Hello Cuties, I am IceBot, an AI helper working for Harman Singh Hira.",
        "| New Apps | Image Updates |\n| -------- | ------------- |\n" f"| {n_new} | {n_img} |",
    ]
    if apps:
        parts.append(None)  # the app list, filled in below to fit the forum's limit
    parts += [
        # A code span, not a link: IceBot is a new forum user, and Discourse refuses a new
        # user's post that links a host they have linked in earlier posts too often ("spamming_host").
        "Explore IceStore: `https://icestore.app/`",
        "To install these apps, add this link as an app store source in ZimaOS:\n"
        "`https://icestore.app/store.json`",
        "Happy self-hosting!",
    ]
    if not apps:
        return report, "\n\n".join(parts) + "\n"
    i = parts.index(None)

    def body(lines):
        return "\n\n".join(parts[:i] + ["\n".join(lines)] + parts[i + 1:]) + "\n"

    full = [f"{n}. {nolink(a['title'])}: {nolink(sentence(a['tagline']))}"
            for n, a in enumerate(apps, 1)]
    if len(md := body(full)) <= FORUM_MAX:
        return report, md
    # Too long for one post (a big week): drop the taglines, then cut the list.
    short = [f"{n}. {nolink(a['title'])}" for n, a in enumerate(apps, 1)]
    if len(md := body(short)) <= FORUM_MAX:
        return report, md
    more = lambda k: f"...and {len(apps) - k} more, all listed on IceStore."
    k = len(short)
    while k and len(body(short[:k] + [more(k)])) > FORUM_MAX:
        k -= 1
    return report, body(short[:k] + [more(k)])


# ---- forum ------------------------------------------------------------------

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None  # a redirect would carry the User-Api-Key header to wherever it points


FORUM_OPENER = urllib.request.build_opener(NoRedirect)


def forum(path, body=None):
    """Call the forum's Discourse API as IceBot (User API Key in ZIMA_FORUM_API_KEY)."""
    key = os.environ.get("ZIMA_FORUM_API_KEY")
    if not key:
        raise RuntimeError("ZIMA_FORUM_API_KEY is not set")
    req = urllib.request.Request(
        FORUM + path, data=json.dumps(body).encode() if body is not None else None,
        headers={"User-Api-Key": key, "Content-Type": "application/json",
                 "User-Agent": "IceStore-weekly-report"})
    try:
        with FORUM_OPENER.open(req, timeout=30) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"forum {path}: HTTP {e.code} {e.read().decode(errors='replace')[:300]}")


def check_forum():
    """Make sure the key works and belongs to IceBot, the account that owns the digest topic."""
    user = (forum("/session/current.json").get("current_user") or {}).get("username")
    if (user or "").lower() != FORUM_USER.lower():
        raise RuntimeError(f"the forum key belongs to {user or 'nobody'}, not {FORUM_USER}")
    log(f"forum key OK: posting as {user} to {FORUM}/t/{FORUM_TOPIC}")
    return user


def todays_reply(user, today):
    """IceBot's reply in the topic made on Auckland day `today`, if any (the opening post doesn't count).

    This catches a post whose posted.json was never saved, so a rerun doesn't post it twice."""
    ids = forum(f"/t/{FORUM_TOPIC}.json")["post_stream"]["stream"][-10:]
    query = "&".join(f"post_ids[]={i}" for i in ids)
    posts = forum(f"/t/{FORUM_TOPIC}/posts.json?{query}")["post_stream"]["posts"]
    return next((p for p in posts if p["post_number"] > 1 and p["username"].lower() == user.lower()
                 and str(day(p["created_at"])) == today), None)


def post_forum(forum_md, today):
    """Reply to the digest topic with forum.md, once per Auckland day (weekly/<day>/posted.json)."""
    if forum_md.strip() == "NO POST":
        log("nothing new this week, not posting")
        return
    if git("cat-file", "-e", f"{REPORTS}:weekly/{today}/posted.json", check=False).returncode == 0:
        log(f"already posted for {today}, not posting again")
        return
    user = check_forum()
    if p := todays_reply(user, today):
        log(f"{user} already replied today (post {p['post_number']}), saving that instead of posting")
        r, raw = {**p, "topic_id": FORUM_TOPIC}, None
    else:
        r, raw = forum("/posts.json", {"topic_id": FORUM_TOPIC, "raw": forum_md}), forum_md
    url = f"{FORUM}/t/{r['topic_slug']}/{r['topic_id']}/{r['post_number']}"
    log(f"posted {url}" if raw else f"recorded {url}")
    receipt = {"url": url, "post_id": r["id"], "raw": raw}  # raw: exactly what was posted
    save({"posted.json": json.dumps(receipt, indent=2, ensure_ascii=False) + "\n"},
         today, subs=(f"weekly/{today}",), what="forum post")


def save(files, day, subs=None, what="weekly report"):
    """Commit `files` in weekly/ and weekly/<day>/ (or `subs`) on the reports branch and push."""
    git("fetch", "-q", "origin", "+refs/heads/reports:refs/remotes/origin/reports", check=False)
    with tempfile.TemporaryDirectory() as tmp:
        wt = str(Path(tmp) / "reports")
        if git("rev-parse", "--verify", "--quiet", REPORTS, check=False).returncode == 0:
            git("worktree", "add", "-B", "reports", wt, REPORTS)
        else:
            git("worktree", "add", "--detach", wt, MAIN)
            run("git", "switch", "--orphan", "reports", cwd=wt)
        try:
            for sub in subs or ("weekly", f"weekly/{day}"):
                for name, body in files.items():
                    p = Path(wt, sub, name)
                    p.parent.mkdir(parents=True, exist_ok=True)
                    p.write_text(body, encoding="utf-8", newline="\n")
            run("git", "add", "weekly", cwd=wt)
            run("git", *BOT, "commit", "-q", "-m", f"{what} {day} [skip ci]", cwd=wt)
            if run("git", "push", "origin", "HEAD:refs/heads/reports", cwd=wt, check=False).returncode:
                log("push rejected, rebasing on origin/reports and retrying once")
                run("git", *BOT, "pull", "-q", "--rebase", "origin", "reports", cwd=wt)
                run("git", "push", "origin", "HEAD:refs/heads/reports", cwd=wt)
        finally:
            git("worktree", "remove", "--force", wt, check=False)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--since", help="ISO date/datetime for the start of the week (Auckland if no zone)")
    ap.add_argument("--dry-run", action="store_true", help="print the files, write and commit nothing")
    ap.add_argument("--forum", choices=("skip", "post", "check"), default="skip",
                    help="post forum.md to the digest topic, or only check the key (default: skip)")
    args = ap.parse_args()
    if args.forum == "check":
        check_forum()
        return

    end = utc(datetime.now(timezone.utc))
    old = git("show", f"{REPORTS}:weekly/state.json", check=False)
    state = json.loads(old.stdout) if old.returncode == 0 else {}
    start_c = None
    if args.since:
        start = utc(parse_since(args.since))
    elif state.get("last_end"):
        # Go on from the last run's end commit, so commits pushed late are not lost. A rerun
        # on the same Auckland day redoes that run's week instead of overwriting it with a sliver.
        key = "start" if day(state["last_end"]) == day(end) else "end"
        start, start_c = utc(parse_since(state[key])), state.get(f"{key}_commit")
    else:
        start = end - timedelta(days=7)
        log("no weekly/state.json on reports, using the last 7 days")
    log(f"week {iso(start)} .. {iso(end)}")

    start_c = start_c or commit_at(start)
    end_c = git("rev-parse", MAIN).stdout.strip()  # main as checked out, just before `end`
    before, after = apps_at(start_c), apps_at(end_c)
    apps = new_apps(start_c, end_c, before, after)
    updated = image_updates(start_c, end_c, before, after)
    store = tracker(ICESTORE, start, end)
    dash = tracker(ICEDASH, start, end, optional=True)

    report, forum_md = render(date_range(start, end), len(apps), len(updated), apps, store, dash)
    new_state = {
        "last_end": iso(end), "start": iso(start), "end": iso(end),
        "start_commit": start_c, "end_commit": end_c,
        "new_apps_count": len(apps), "image_updates_count": len(updated),
        "icestore": store, "icedash": dash,
        "new_apps": apps, "image_updates": updated,
    }
    files = {"report.txt": report, "forum.md": forum_md,
             "state.json": json.dumps(new_state, indent=2, ensure_ascii=False) + "\n"}

    if args.dry_run:
        sys.stdout.reconfigure(encoding="utf-8")
        for name, body in files.items():
            print(f"===== weekly/{name} =====\n{body}", end="\n")
        return
    today = end.astimezone(NZ).strftime("%Y-%m-%d")
    save(files, today)
    log("committed and pushed to reports")
    if args.forum == "post":
        post_forum(forum_md, today)


if __name__ == "__main__":
    main()
