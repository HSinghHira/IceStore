#!/usr/bin/env python3
"""Refresh jsDelivr after a publish to the `cdn` branch, then check it.

Usage: cdn_refresh.py <bundle dir> <changed paths file>
Env:   GITHUB_REPOSITORY, CDN_BRANCH (default cdn), GITHUB_STEP_SUMMARY

jsDelivr caches files from a branch (and which commit the branch name means)
for up to 12 hours, so a new store would reach people up to half a day late.
Its free purge API (no key) drops the cached copy of one URL:
    https://purge.jsdelivr.net/gh/<owner>/<repo>@cdn/<path>
This purges the files every client reads first (store.json, index*.json,
metadata.*, the zips) and every file that changed since the last publish.

Then it downloads the main files from jsDelivr and compares them with what
was published, and checks the zips on raw.githubusercontent.com too (no
Cloudflare there, and no 20 MB limit). The results go to the job summary.

Exit 1 only if store.json or index.json is still not served right after the
retries: the branch is already published correctly then, but the run turns
red so it is noticed. Zips that jsDelivr does not serve (over 20 MB) and
failed purges are warnings.
"""
import hashlib
import os
import re
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO = os.environ["GITHUB_REPOSITORY"]
BRANCH = os.environ.get("CDN_BRANCH", "cdn")
CDN = f"https://cdn.jsdelivr.net/gh/{REPO}@{BRANCH}"
PURGE = f"https://purge.jsdelivr.net/gh/{REPO}@{BRANCH}"
RAW = f"https://raw.githubusercontent.com/{REPO}/{BRANCH}"
UA = {"User-Agent": "IceStore-release-workflow"}
MAX_PURGE = 600            # more changed files than this: purge the entry files only
MAX_POLLED = 2500          # ... plus at most this many one-app and bundle store files
JSDELIVR_FILE_LIMIT = 20 * 1024 * 1024
REQUIRED = ["store.json", "index.json"]
CHECKED = ["store.json", "index.json", "metadata.sha256", "store.zip", "latest.zip"]


def fetch(url: str, timeout: int = 120) -> tuple[int, bytes]:
    req = urllib.request.Request(url, headers=UA)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, b""
    except Exception as e:  # network trouble: report it, never crash the job
        print(f"  {url}: {e}")
        return 0, b""


def purge(path: str) -> tuple[str, bool]:
    for attempt in range(3):
        status, _ = fetch(f"{PURGE}/{path}", timeout=60)
        if status == 200:
            return path, True
        time.sleep(2 * (attempt + 1))
    return path, False


def main() -> int:
    bundle = Path(sys.argv[1])
    changed = [l.strip() for l in Path(sys.argv[2]).read_text().splitlines() if l.strip()]

    entry = sorted(
        str(p.relative_to(bundle)) for p in bundle.iterdir()
        if p.is_file() and (p.suffix == ".json" or p.name.startswith("metadata.") or p.suffix == ".zip")
    )
    entry += [p for p in ("store/digest_cache.txt",) if (bundle / p).is_file()]
    if len(changed) > MAX_PURGE:
        # One-app and bundle stores (one/<app>/, bundles/<id>/): their index.json, metadata.* and
        # store.zip are what ZimaOS and CasaOS read first and check for updates, so they still go.
        polled = [p for p in changed if re.fullmatch(
            r"(one|bundles)/[^/]+/(index\.json|metadata\.tar\.gz|metadata\.sha256|store\.zip)", p)][:MAX_POLLED]
        print(f"::warning::{len(changed)} files changed; purging only the {len(entry)} entry files "
              f"and {len(polled)} one-app and bundle index.json/metadata/store.zip files. "
              "Other changed app files reach jsDelivr within 12 hours.")
        targets = sorted(set(entry) | set(polled))
    else:
        targets = sorted(set(entry) | set(changed))

    with ThreadPoolExecutor(8) as pool:
        results = list(pool.map(purge, targets))
    failed = [p for p, ok in results if not ok]
    print(f"jsDelivr purge: {len(targets) - len(failed)}/{len(targets)} purged")
    if failed:
        print(f"::warning::jsDelivr purge failed for {len(failed)} file(s) (first: {failed[0]}); "
              "they refresh on their own within 12 hours")

    rows, bad_required = [], []
    for name in CHECKED:
        want = hashlib.sha256((bundle / name).read_bytes()).hexdigest()
        size = (bundle / name).stat().st_size
        cdn_ok = False
        for attempt in range(6):          # up to ~2.5 minutes for the purge to land
            status, body = fetch(f"{CDN}/{name}")
            cdn_ok = status == 200 and hashlib.sha256(body).hexdigest() == want
            if cdn_ok or (status not in (0, 200) and size > JSDELIVR_FILE_LIMIT):
                break
            time.sleep(30)
        cdn_note = "✅ serves this build" if cdn_ok else f"❌ HTTP {status}" if status != 200 else "❌ older copy"
        raw_note = ""
        if name.endswith(".zip"):
            rs, rbody = fetch(f"{RAW}/{name}", timeout=300)
            raw_ok = rs == 200 and hashlib.sha256(rbody).hexdigest() == want
            raw_note = "✅" if raw_ok else f"❌ HTTP {rs}"
        rows.append((name, f"{size / 1024 / 1024:.1f} MB", cdn_note, raw_note))
        print(f"{name}: jsDelivr {cdn_note}{'; raw ' + raw_note if raw_note else ''}")
        if not cdn_ok:
            if name in REQUIRED:
                bad_required.append(name)
                print(f"::error::jsDelivr does not serve this build's {name} yet: {CDN}/{name}")
            else:
                print(f"::warning::jsDelivr does not serve this build's {name}: {CDN}/{name}"
                      + (" (over its 20 MB file limit)" if size > JSDELIVR_FILE_LIMIT else ""))

    summary = os.environ.get("GITHUB_STEP_SUMMARY")
    if summary:
        with open(summary, "a", encoding="utf-8") as f:
            f.write(f"### CDN branch `{BRANCH}`\n\n")
            f.write(f"Purged {len(targets) - len(failed)} of {len(targets)} jsDelivr URLs.\n\n")
            f.write("| File | Size | jsDelivr | raw.githubusercontent.com |\n|---|---|---|---|\n")
            for name, size, cdn_note, raw_note in rows:
                f.write(f"| [{name}]({CDN}/{name}) | {size} | {cdn_note} | {raw_note or '–'} |\n")
            f.write("\n")
    return 1 if bad_required else 0


if __name__ == "__main__":
    sys.exit(main())
