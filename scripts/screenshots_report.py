#!/usr/bin/env python3
"""List the apps on main that have no screenshots, as one Markdown file.

Writes `screenshots-missing.md` at the root of the `reports` branch (one file,
overwritten on each run) so it is easy to see which apps still need screenshots.
An app counts as having screenshots when Apps/<app>/ holds a screenshot-* image,
the same rule the screenshots-hunter skill uses. Never commits to main.

    python3 scripts/screenshots_report.py            # write and push to `reports`
    python3 scripts/screenshots_report.py --print    # only print the file
"""
import argparse, re, subprocess, sys, tempfile
from datetime import datetime, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

import yaml

ROOT = Path(__file__).resolve().parent.parent
APPS = ROOT / "Apps"
NZ = ZoneInfo("Pacific/Auckland")
MAIN, REPORTS = "origin/main", "origin/reports"
OUT = "screenshots-missing.md"
SHOT_EXT = (".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg")
REPO_URL = "https://github.com/HSinghHira/IceStore"
BOT = ["-c", "user.name=github-actions[bot]",
       "-c", "user.email=41898282+github-actions[bot]@users.noreply.github.com"]


def log(msg):
    print(f"[screenshots-report] {msg}", file=sys.stderr)


def run(*cmd, check=True, cwd=None):
    # cmd is a fixed git argument list run without a shell.
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=cwd, encoding="utf-8")  # nosemgrep: python.lang.security.audit.dangerous-subprocess-use-audit
    if check and r.returncode:
        raise RuntimeError(f"{' '.join(cmd)} failed: {r.stderr.strip()}")
    return r


def git(*args, check=True, cwd=None):
    return run("git", *args, check=check, cwd=cwd or ROOT)


def has_shots(d):
    return any(f.name.lower().startswith("screenshot") and f.name.lower().endswith(SHOT_EXT) for f in d.iterdir())


def front_matter(d):
    p = d / "README.md"
    if not p.exists():
        return {}
    m = re.match(r"^---\r?\n(.*?)\r?\n---\r?\n", p.read_text(encoding="utf-8"), re.S)
    try:
        return (yaml.safe_load(m.group(1)) or {}) if m else {}
    except yaml.YAMLError:
        return {}


def casaos(d):
    try:
        return (yaml.safe_load((d / "docker-compose.yml").read_text(encoding="utf-8")) or {}).get("x-casaos") or {}
    except (OSError, yaml.YAMLError):
        return {}


def cell(s):
    return str(s or "").replace("|", "\\|").replace("\n", " ").strip()


def missing():
    rows, total = [], 0
    for d in sorted(p for p in APPS.iterdir() if p.is_dir()):
        total += 1
        if has_shots(d):
            continue
        meta, fm = casaos(d), front_matter(d)
        title = meta.get("title") or {}
        title = (title.get("en_US") or title.get("en_us") or next(iter(title.values()), "")) if isinstance(title, dict) else title
        rows.append({
            "app": d.name,
            "title": title or d.name,
            "category": meta.get("category") or "",
            "source": fm.get("source") or meta.get("repo") or "",
            "site": fm.get("site") or meta.get("docs") or "",
        })
    return rows, total


def render(rows, total):
    now = datetime.now(timezone.utc).astimezone(NZ)
    done = total - len(rows)
    lines = [
        "# Apps with no screenshots",
        "",
        f"Updated {now:%A %d %B %Y, %H:%M} NZ time. **{len(rows)} of {total} apps** have no screenshots "
        f"({done} have them, {done * 100 // max(total, 1)}%).",
        "",
        "An app has screenshots when `Apps/<app>/` holds a `screenshot-*` image. To add them, run "
        "`/screenshots-hunter` or put `screenshot-1.png`, `screenshot-2.png`, ... in the app folder and list them "
        "under `screenshot_link:` in its `docker-compose.yml`. This file is rewritten every Saturday by the "
        "Screenshots report workflow, or when it is run by hand.",
        "",
        "| # | App | Folder | Category | Upstream | Website |",
        "|--:|-----|--------|----------|----------|---------|",
    ]
    for i, r in enumerate(rows, 1):
        folder = f"[`{r['app']}`]({REPO_URL}/tree/main/Apps/{r['app']})"
        src = f"[repo]({r['source']})" if r["source"] else ""
        site = f"[site]({r['site']})" if r["site"] and r["site"] != r["source"] else ""
        lines.append(f"| {i} | {cell(r['title'])} | {folder} | {cell(r['category'])} | {src} | {site} |")
    lines += ["", "## Plain list", "", "```"] + [r["app"] for r in rows] + ["```", ""]
    return "\n".join(lines)


def save(body):
    """Write OUT at the root of the reports branch and push. Leaves the rest of the branch alone."""
    git("fetch", "-q", "origin", "+refs/heads/reports:refs/remotes/origin/reports", check=False)
    with tempfile.TemporaryDirectory() as tmp:
        wt = str(Path(tmp) / "reports")
        if git("rev-parse", "--verify", "--quiet", REPORTS, check=False).returncode == 0:
            git("worktree", "add", "-B", "reports", wt, REPORTS)
        else:
            git("worktree", "add", "--detach", wt, MAIN)
            git("switch", "--orphan", "reports", cwd=wt)
        try:
            Path(wt, OUT).write_text(body, encoding="utf-8", newline="\n")
            git("add", OUT, cwd=wt)
            if git("diff", "--cached", "--quiet", cwd=wt, check=False).returncode == 0:
                log("no change since the last run")
                return
            day = datetime.now(timezone.utc).astimezone(NZ).date().isoformat()
            git(*BOT, "commit", "-q", "-m", f"screenshots report {day} [skip ci]", cwd=wt)
            if git("push", "origin", "HEAD:refs/heads/reports", cwd=wt, check=False).returncode:
                log("push rejected, rebasing on origin/reports and retrying once")
                git(*BOT, "pull", "-q", "--rebase", "origin", "reports", cwd=wt)
                git("push", "origin", "HEAD:refs/heads/reports", cwd=wt)
            log(f"pushed {OUT} to reports")
        finally:
            git("worktree", "remove", "--force", wt, check=False)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--print", action="store_true", help="print the file instead of pushing it")
    a = ap.parse_args()
    rows, total = missing()
    log(f"{len(rows)} of {total} apps have no screenshots")
    body = render(rows, total)
    if a.print:
        print(body)
    else:
        save(body)


if __name__ == "__main__":
    main()
