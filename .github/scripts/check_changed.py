#!/usr/bin/env python3
"""Run the IceStore checker only on apps that changed.

This runs in GitHub Actions (validate.yml: on pull requests, and before every
publish in release-store.yml). Locally it is optional: `just check` / `just
check-all`; nothing runs it on its own.

    python .github/scripts/check_changed.py               # local changes
    python .github/scripts/check_changed.py --since REV   # changes in REV...HEAD
    python .github/scripts/check_changed.py --all         # every app
    add --keep-going to check every app instead of stopping at the first ERROR
    (the default in GitHub Actions)

An app counts as changed when anything under Apps/<app>/, docker/<app>/ or
.github/workflows/build-<app>.yml changed. Without --since, "changed" means new,
edited, or committed but not pushed (@{u}..HEAD). With --since REV it means
changed between the merge-base of REV and HEAD, and HEAD (git diff REV...HEAD);
when REV is not in the history (a force push), every app is checked.
If the checker, this script or validate.yml changed, every app is checked. If docker/_common/
changed, every app built on it (its Dockerfile copies --from=common) is checked.

Each checked app also gets `docker compose -f Apps/<app>/docker-compose.yml
config -q` (skipped with a note when docker is not installed, except in CI).
In GitHub Actions every ERROR is also printed as a ::error file=...:: line, so
it shows on the pull request. Exit code 1 when any app has an ERROR.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CHECKER = ".claude/skills/icestore/scripts/check_app.py"
SELF = ".github/scripts/check_changed.py"
WORKFLOW = ".github/workflows/validate.yml"
CI = os.environ.get("GITHUB_ACTIONS") == "true"
PATTERNS = [
    re.compile(r"^Apps/([^/]+)/"),
    re.compile(r"^docker/([^/]+)/"),
    re.compile(r"^\.github/workflows/build-([^/]+)\.ya?ml$"),
]
SUMMARY = re.compile(r"^(\S+): (\d+) error\(s\), \d+ warning\(s\)$")


def git_lines(*args):
    r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    return r.stdout.splitlines() if r.returncode == 0 else None


def changed_files(since):
    """The changed paths, or None when the range cannot be read (check everything)."""
    if since:
        return git_lines("diff", "--name-only", f"{since}...HEAD")
    files = set(git_lines("diff", "--name-only", "HEAD") or [])                  # edited, staged or not
    files |= set(git_lines("ls-files", "--others", "--exclude-standard") or [])  # new files
    files |= set(git_lines("diff", "--name-only", "@{u}..HEAD") or [])           # committed, not pushed
    return files


def all_apps():
    return sorted(p.name for p in (ROOT / "Apps").iterdir() if p.is_dir())


def common_apps():
    return sorted(p.parent.name for p in (ROOT / "docker").glob("*/Dockerfile")
                  if "COPY --from=common" in p.read_text(encoding="utf-8", errors="ignore"))


def pick_apps(args):
    if args.all:
        return all_apps()
    files = changed_files(args.since)
    if files is None:
        print(f"Cannot diff {args.since}...HEAD (not in this clone's history); checking every app.")
        return all_apps()
    files = set(files)
    if CHECKER in files or SELF in files or WORKFLOW in files:
        return all_apps()
    apps = {m.group(1) for f in files for p in PATTERNS if (m := p.match(f))}
    if any(f.startswith("docker/_common/") for f in files):
        apps |= set(common_apps())
    # skip apps that were deleted (and docker/_common itself)
    return sorted(a for a in apps if (ROOT / "Apps" / a).is_dir())


def error_file(app, msg):
    """Best guess at the file an ERROR is about, and its line if the message gives one."""
    m = re.search(r"docker-compose\.yml line (\d+)", msg)
    if m:
        return f"Apps/{app}/docker-compose.yml", m.group(1)
    m = re.search(rf"(docker/{re.escape(app)}/[\w.-]+)", msg)
    if m and (ROOT / m.group(1)).is_file():
        return m.group(1), None
    if f"build-{app}.yml" in msg:
        return f".github/workflows/build-{app}.yml", None
    m = re.match(r"(aio-init\.sh|run-svc\.sh|supervisord\.conf|nginx\.conf\.tpl|Dockerfile|capture-meta\.sh)\b", msg)
    if m and (ROOT / "docker" / app / m.group(1)).is_file():
        return f"docker/{app}/{m.group(1)}", None
    if msg.startswith("README.md"):
        return f"Apps/{app}/README.md", None
    return f"Apps/{app}/docker-compose.yml", None


def annotate(path, line, msg):
    msg = msg.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
    print(f"::error file={path}{f',line={line}' if line else ''}::{msg}", flush=True)


def run_checker(apps, keep_going):
    """Returns the apps that have an ERROR."""
    failed = []
    if not keep_going:
        for app in apps:
            if subprocess.run([sys.executable, CHECKER, ".", app], cwd=ROOT).returncode != 0:
                return [app]
        return []
    # One run for all apps: the checker reads every compose file once for the port scan.
    # A list of arguments, no shell: sys.executable, a fixed path and Apps/ folder names.
    # nosemgrep: python.lang.security.audit.dangerous-subprocess-use-audit
    p = subprocess.Popen([sys.executable, CHECKER, ".", *apps], cwd=ROOT, stdout=subprocess.PIPE,
                         text=True, encoding="utf-8", errors="replace")
    pending = []
    for raw in p.stdout:
        line = raw.rstrip("\n")
        print(line, flush=True)
        if line.startswith("ERROR "):
            pending.append(line[6:])
        m = SUMMARY.match(line)
        if m:
            app = m.group(1)
            if CI:
                for msg in pending:
                    annotate(*error_file(app, msg), f"{app}: {msg}")
            if int(m.group(2)):
                failed.append(app)
            pending = []
    if p.wait() != 0 and not failed:
        failed.append("(checker)")
        if CI:
            annotate(CHECKER, None, f"check_app.py exited with code {p.returncode}")
    return failed


def compose_config(apps, keep_going):
    """`docker compose config -q` on each app's compose file. Returns the apps that fail."""
    if not shutil.which("docker"):
        if CI:
            annotate(SELF, None, "docker is not installed, so docker compose config could not run")
            return ["(docker)"]
        print("docker not found: skipping docker compose config (CI runs it).")
        return []
    print(f"\ndocker compose config on {len(apps)} app(s)", flush=True)
    env = {**os.environ, "AppID": "app", "TZ": "UTC", "PUID": "1000", "PGID": "1000"}
    failed = []
    for app in apps:
        f = f"Apps/{app}/docker-compose.yml"
        if not (ROOT / f).is_file():
            continue
        r = subprocess.run(["docker", "compose", "-f", f, "config", "-q"], cwd=ROOT, env=env,
                           capture_output=True, text=True)
        if r.returncode:
            msg = (r.stderr or r.stdout).strip() or f"exit code {r.returncode}"
            print(f"ERROR {app}: docker compose config: {msg}", flush=True)
            if CI:
                annotate(f, None, f"{app}: docker compose config: {msg}")
            failed.append(app)
            if not keep_going:
                break
    return failed


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--all", action="store_true", help="check every app")
    ap.add_argument("--since", metavar="REV", help="check apps changed in REV...HEAD")
    ap.add_argument("--keep-going", action="store_true", default=CI,
                    help="report every app with an ERROR (default in GitHub Actions)")
    args = ap.parse_args()

    apps = pick_apps(args)
    if not apps:
        print("No app changes to check.")
        return 0

    print(f"Checking {len(apps)} app(s): {', '.join(apps)}", flush=True)
    failed = run_checker(apps, args.keep_going)
    if failed and not args.keep_going:
        return 1
    failed += compose_config(apps, args.keep_going)
    if failed:
        print(f"\n{len(failed)} app(s) with errors: {', '.join(failed)}")
        return 1
    print(f"\nAll {len(apps)} app(s) passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
