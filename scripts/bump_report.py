#!/usr/bin/env python3
"""Daily report of upstream version bumps on main that need a look (major, unknown, downgrade).

Versions live in three places, all compared between the main commit at start and at end:
  - docker/<app>/Dockerfile  FROM image:tag      (bumped daily by update_upstream.py)
  - docker/<app>/Dockerfile  ARG <NAME>_VERSION/_REF/_COMMIT/...=value   (source pins)
  - Apps/<app>/docker-compose.yml  image: repo:tag   (upstream images run as they are)
IceStore's own ghcr.io/hsinghhira/* tags are left out: they follow docker/<app>/VERSION,
which only ever gets a patch bump.

Reads and writes only the `reports` branch (bumps/), never main.
  python3 scripts/bump_report.py --dry-run --since 2026-11-28   # print, write nothing
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

import yaml

NZ = ZoneInfo("Pacific/Auckland")
MAIN, REPORTS = "origin/main", "origin/reports"
OWN = re.compile(r"^ghcr\.io/hsinghhira/", re.I)
FROM_RE = re.compile(r"^FROM\s+(?:--platform=\S+\s+)?([^\s:@$]+):([^\s@$]+)", re.I)
ARG_RE = re.compile(r"^ARG\s+([A-Z0-9_]*(?:VERSION|_VER|_TAG|_REF|_SHA|_COMMIT|_RELEASE))=(\S+)", re.I)
FILE_RE = re.compile(r"^(?:docker/([^/]+)/Dockerfile|Apps/([^/]+)/docker-compose\.yml)$")
GITHUB_RE = re.compile(r"https://github\.com/([\w.-]+)/([\w.-]+?)(?:\.git)?(?=[/\s\"'#]|$)")
NOTE_RE = re.compile(r"breaking|migrat|deprecat|removed|rename|required", re.I)
BOT = ["-c", "user.name=github-actions[bot]",
       "-c", "user.email=41898282+github-actions[bot]@users.noreply.github.com"]


def log(msg):
    print(f"[bump-report] {msg}", file=sys.stderr)


def run(*cmd, env=None, check=True, cwd=None):
    # cmd is an argument list run without a shell, and every caller passes fixed git/gh
    # commands, so there is nothing to inject into.
    r = subprocess.run(cmd, capture_output=True, text=True, env=env, cwd=cwd, encoding="utf-8")  # nosemgrep: python.lang.security.audit.dangerous-subprocess-use-audit
    if check and r.returncode:
        raise RuntimeError(f"{' '.join(cmd)} failed: {r.stderr.strip()}")
    return r


def git(*args, check=True):
    return run("git", *args, check=check)


def iso(dt):
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def parse_since(s):
    """An ISO date or datetime; without a zone it is Auckland time."""
    dt = datetime.fromisoformat(s.replace("Z", "+00:00"))
    return (dt if dt.tzinfo else dt.replace(tzinfo=NZ)).astimezone(timezone.utc).replace(microsecond=0)


def day(when):
    """Auckland calendar date of a datetime or ISO string."""
    return (parse_since(when) if isinstance(when, str) else when).astimezone(NZ).date()


def nz(dt):
    return dt.astimezone(NZ).strftime("%Y-%m-%d %H:%M")


# ---- version comparison -----------------------------------------------------

RANK = {"downgrade": 0, "major": 1, "unknown": 2, "minor/patch": 3}
SEMVER = re.compile(r"^v?(\d+)\.(\d+)(?:\.(\d+))?(.*)$")


def parse(tag):
    """'v1.2.3-alpine' -> ((1, 2, 3), '-alpine'); None for dates, hashes, 'latest', ..."""
    m = SEMVER.match(tag)
    if not m or (len(m.group(1)) == 4 and m.group(1)[:2] in ("19", "20")):  # 2026.10.09 is a date
        return None
    suffix = m.group(4)
    if suffix and suffix[0] not in "-+_":
        return None
    return (int(m.group(1)), int(m.group(2)), int(m.group(3) or 0)), suffix


def classify(old, new):
    """'major', 'minor/patch', 'unknown' or 'downgrade' for a tag change old -> new."""
    a, b = parse(old), parse(new)
    if not a or not b or re.sub(r"\d+", "0", a[1]) != re.sub(r"\d+", "0", b[1]):
        return "unknown"  # can't parse, or the tag style changed (-alpine -> -bookworm)
    if b[0] < a[0] or (b[0] == a[0] and b[1] != a[1] and _nums(b[1]) < _nums(a[1])):
        return "downgrade"
    (a1, a2, _), (b1, b2, _) = a[0], b[0]
    if b1 > a1 or (a1 == b1 == 0 and b2 > a2):
        return "major"
    return "minor/patch"


def _nums(suffix):
    return [int(n) for n in re.findall(r"\d+", suffix)]


# ---- where versions live ----------------------------------------------------

def show(commit, path):
    r = git("show", f"{commit}:{path}", check=False)
    return r.stdout if r.returncode == 0 else ""


def versions(path, text):
    """{where: version} for one Dockerfile or compose file.

    An image used more than once (debian:bookworm-slim and debian:trixie-slim) gets one key per
    use, the later ones numbered in file order ("Dockerfile FROM debian #2")."""
    found = {}

    def add(where, value):
        n = 1
        while (key := where if n == 1 else f"{where} #{n}") in found:
            n += 1
        found[key] = value

    if path.endswith("Dockerfile"):
        for line in text.splitlines():
            line = line.strip()
            if m := FROM_RE.match(line):
                if not OWN.match(m.group(1)):
                    add(f"Dockerfile FROM {m.group(1)}", m.group(2))
            elif m := ARG_RE.match(line):
                add(f"Dockerfile ARG {m.group(1)}", m.group(2).strip("\"'"))
        return found
    try:
        services = (yaml.safe_load(text) or {}).get("services") or {}
    except yaml.YAMLError:
        log(f"{path}: does not parse, skipped")
        return found
    for svc in services.values():
        image = str((svc or {}).get("image") or "").split("@")[0]
        repo, _, tag = image.rpartition(":")
        if repo and "/" not in tag and not OWN.match(repo):
            add(f"compose image {repo}", tag)
    return found


def source_repo(app):
    """GitHub owner/repo from Apps/<app>/README.md `source:`, and a project URL (source, else site).

    No compose file has an x-casaos project_url, so the README front matter stands in for it."""
    readme = show(MAIN, f"Apps/{app}/README.md")
    src, site = (re.search(rf"(?m)^{k}:\s*(\S+)", readme) for k in ("source", "site"))
    url = (src or site).group(1) if (src or site) else ""
    g = GITHUB_RE.match(src.group(1) + " ") if src else None
    return (f"{g.group(1)}/{g.group(2)}" if g else None), url


def github_repo(app, where, dockerfile):
    """The GitHub repo that publishes the version at `where`, and the app's own project URL."""
    src, url = source_repo(app)
    kind, _, name = re.sub(r" #\d+$", "", where).partition(" ")[2].partition(" ")
    if kind == "ARG":
        for line in dockerfile.splitlines():
            if name in line and (g := GITHUB_RE.search(line)) and g.group(1).lower() != "hsinghhira":
                return f"{g.group(1)}/{g.group(2)}", url
        return src, url
    if name.lower().startswith("ghcr.io/"):
        parts = name.split("/")
        if src and src.split("/")[0].lower() == parts[1].lower():
            return src, url  # same owner: the app's repo (fluxerapp/fluxer-api is built from fluxerapp/fluxer)
        if len(parts) >= 3:
            return f"{parts[1]}/{parts[2]}", url
    if src:  # docker hub lissy93/dashy -> github Lissy93/dashy: same owner or same name
        owner, repo = src.lower().split("/")
        bits = name.lower().split("/")
        if bits[-1] == repo or (len(bits) > 1 and bits[-2] == owner):
            return src, url
    return None, url


def notes(repo, tag, image):
    """(link, breaking lines) for the release of `tag` in `repo`, else its releases page.

    Image tags often drop the release's leading v (0.81.0 / v0.81.0), and monorepos tag
    releases <image>@<tag> (fluxer-api@2026.1128.25912), so those spellings are tried too."""
    tries = dict.fromkeys([tag, tag[1:] if tag.startswith("v") else f"v{tag}",
                           f"{image.rsplit('/', 1)[-1]}@{tag}"])
    for t in tries:
        r = run("gh", "api", f"repos/{repo}/releases/tags/{t}", "--jq", ".body", check=False)
        if r.returncode and "HTTP 404" not in r.stderr:  # rate limit, outage: say so, don't hide it
            log(f"gh api {repo} release {t}: {r.stderr.strip() or 'failed'}")
        if r.returncode == 0:
            lines = [l.replace("**", "").strip().lstrip(">-*• ").strip() for l in r.stdout.splitlines()]
            return (f"https://github.com/{repo}/releases/tag/{t}",
                    [l[:200] for l in lines if l and NOTE_RE.search(l)][:5])
    r = run("gh", "api", f"repos/{repo}", "--silent", check=False)
    if r.returncode:
        if "HTTP 404" not in r.stderr:
            log(f"gh api {repo}: {r.stderr.strip() or 'failed'}")
        return None, []  # ghcr.io/ente/server is not a GitHub repo
    return f"https://github.com/{repo}/releases", []


# ---- report -----------------------------------------------------------------

def commit_at(when):
    return git("rev-list", "-1", "--first-parent", f"--before={iso(when)}", MAIN).stdout.strip() or None


def changes(start_c, end_c):
    if not start_c or start_c == end_c:
        return []
    out = git("diff", "--name-only", start_c, end_c, "--", "docker", "Apps").stdout.split()
    entries = []
    for path in sorted(p for p in out if FILE_RE.match(p)):
        app = next(g for g in FILE_RE.match(path).groups() if g)
        old, new_text = versions(path, show(start_c, path)), show(end_c, path)
        for where, new in versions(path, new_text).items():
            if where in old and old[where] != new:
                entries.append({"app": app, "old": old[where], "new": new,
                                "kind": classify(old[where], new), "where": where,
                                "dockerfile": new_text if path.endswith("Dockerfile") else ""})
    return entries


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--since", help="ISO date/datetime for the start (Auckland if no zone)")
    ap.add_argument("--dry-run", action="store_true", help="print the files, write and commit nothing")
    args = ap.parse_args()

    end = datetime.now(timezone.utc).replace(microsecond=0)
    old = git("show", f"{REPORTS}:bumps/state.json", check=False)
    state = json.loads(old.stdout) if old.returncode == 0 else {}
    start_c = None
    if args.since:
        start = parse_since(args.since)
    elif state.get("last_end"):
        # Go on from the last run's end commit, so commits pushed late are not lost. A rerun
        # on the same Auckland day redoes that run's window instead of overwriting it with a sliver.
        key = "start" if day(state["last_end"]) == day(end) else "end"
        start, start_c = parse_since(state[key]), state.get(f"{key}_commit")
    else:
        start = end - timedelta(hours=24)
        log("no bumps/state.json on reports, using the last 24 hours")
    log(f"window {iso(start)} .. {iso(end)}")
    start_c = start_c or commit_at(start)
    end_c = git("rev-parse", MAIN).stdout.strip()  # main as checked out, just before `end`

    # One entry per app: its most serious change; any other changed versions go under "others".
    by_app = {}
    for e in changes(start_c, end_c):
        by_app.setdefault(e["app"], []).append(e)
    minor, review = 0, []
    for app in sorted(by_app):
        group = sorted(by_app[app], key=lambda e: (RANK[e["kind"]], e["where"]))
        e = group[0]
        if e["kind"] == "minor/patch":
            minor += 1
            continue
        repo, url = github_repo(app, e["where"], e.pop("dockerfile"))
        image = re.sub(r" #\d+$", "", e["where"]).rsplit(" ", 1)[-1]
        link, e["lines"] = notes(repo, e["new"], image) if repo else (None, [])
        e["link"] = link or url or "no link"
        e["others"] = [{k: o[k] for k in ("old", "new", "kind", "where")} for o in group[1:]]
        review.append(e)

    if review:
        out = [f"Bumps since {nz(start)} (Pacific/Auckland): {minor} minor/patch, {len(review)} to review"]
        for i, e in enumerate(review, 1):
            more = f" (+{len(e['others'])} more)" if e["others"] else ""
            out.append(f"{i}. {e['app']}: {e['old']} -> {e['new']} ({e['kind']}) | {e['where']}{more} | {e['link']}")
            out += [f"   - {l}" for l in e["lines"]]
        latest = "\n".join(out) + "\n"
    else:
        latest = f"NO MAJOR BUMPS ({minor} minor/patch bumps since {nz(start)})\n"
    new_state = {"last_end": iso(end), "start": iso(start), "end": iso(end),
                 "start_commit": start_c, "end_commit": end_c,
                 "minor_patch": minor, "entries": review}
    files = {"latest.txt": latest,
             "state.json": json.dumps(new_state, indent=2, ensure_ascii=False) + "\n"}

    if args.dry_run:
        sys.stdout.reconfigure(encoding="utf-8")
        for name, body in files.items():
            print(f"===== bumps/{name} =====\n{body}")
        return
    save(files, end.astimezone(NZ).strftime("%Y-%m-%d"))
    log("committed and pushed to reports")


def save(files, day):
    """Commit bumps/ and bumps/<day>/ on the reports branch (orphan if new) and push."""
    with tempfile.TemporaryDirectory() as tmp:
        wt = str(Path(tmp) / "reports")
        if git("rev-parse", "--verify", "--quiet", REPORTS, check=False).returncode == 0:
            git("worktree", "add", "-B", "reports", wt, REPORTS)
        else:
            git("worktree", "add", "--detach", wt, MAIN)
            run("git", "switch", "--orphan", "reports", cwd=wt)
        try:
            for sub in ("bumps", f"bumps/{day}"):
                for name, body in files.items():
                    p = Path(wt, sub, name)
                    p.parent.mkdir(parents=True, exist_ok=True)
                    p.write_text(body, encoding="utf-8", newline="\n")
            run("git", "add", "bumps", cwd=wt)
            run("git", *BOT, "commit", "-q", "-m", f"bump report {day} [skip ci]", cwd=wt)
            if run("git", "push", "origin", "HEAD:refs/heads/reports", cwd=wt, check=False).returncode:
                log("push rejected, rebasing on origin/reports and retrying once")
                run("git", *BOT, "pull", "-q", "--rebase", "origin", "reports", cwd=wt)
                run("git", "push", "origin", "HEAD:refs/heads/reports", cwd=wt)
        finally:
            git("worktree", "remove", "--force", wt, check=False)


if __name__ == "__main__":
    main()
