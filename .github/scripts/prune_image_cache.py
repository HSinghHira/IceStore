"""Trim the build-appstore-action image caches before a store build.

The action looks up every image's digest and size in its registry, one by one,
which is most of the store build time. It keeps the answers in
.cache/build_appstore/*.json, keyed "<image>|<arch>", and never expires them.
The workflow keeps that folder between runs and starts a new cache every week.

Tags that name an exact release (x.y or a commit sha, or an @digest) never
move, so their answers are kept for the whole week.

Tags that can move (latest, main, 16-alpine, ...) are kept for a few hours
only (MOVING_TTL_HOURS, default 6), so a rebuilt :latest image reaches the
store within that time. The action's cache has no timestamps, so this script
keeps its own in moving-tag-stamps.json:

  prune_image_cache.py          before the build: drop moving entries whose
                                stamp is missing or older than the TTL
  prune_image_cache.py --stamp  after the build: stamp the moving entries the
                                build just looked up
"""

import json
import os
import re
import sys
import time
from pathlib import Path

CACHE_DIR = Path(".cache/build_appstore")
FILES = {
    "image-digest-cache.json": "image_digest_cache",
    "image-size-cache.json": "image_size_cache",
}
STAMPS = CACHE_DIR / "moving-tag-stamps.json"  # {"<file>|<key>": unix time looked up}
TTL_SECONDS = float(os.environ.get("MOVING_TTL_HOURS", "6")) * 3600

MOVING_WORDS = re.compile(
    r"latest|main|master|stable|edge|nightly|dev|develop|beta|alpha|rc|next|release|canary|preview",
    re.I,
)
EXACT_VERSION = re.compile(r"\d+\.\d+")      # 1.2, v2.14.0, 20.0-20261015
COMMIT_SHA = re.compile(r"^[0-9a-f]{7,40}$")  # 20fb631


def tag_of(key: str) -> str | None:
    image = key.split("|", 1)[0]
    if "@" in image:  # already pinned to a digest, never changes
        return "@"
    last = image.rsplit("/", 1)[-1]
    return last.split(":", 1)[1] if ":" in last else None  # no tag = latest


def is_fixed(key: str) -> bool:
    tag = tag_of(key)
    if tag == "@":
        return True
    if not tag or MOVING_WORDS.search(tag):
        return False
    return bool(EXACT_VERSION.search(tag) or COMMIT_SHA.match(tag))


def load_json(path: Path) -> dict | None:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return None


def save_json(path: Path, data: dict) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


def prune(stamps: dict, now: float) -> dict:
    fresh_stamps = {}
    for name, field in FILES.items():
        path = CACHE_DIR / name
        if not path.exists():
            print(f"{name}: no cache yet, full lookup")
            continue
        data = load_json(path)
        if not isinstance(data, dict) or not isinstance(data.get(field), dict):
            print(f"{name}: unreadable, removed")
            path.unlink()
            continue
        entries = data[field]
        kept, fixed, fresh = {}, 0, 0
        for key, value in entries.items():
            if is_fixed(key):
                kept[key] = value
                fixed += 1
                continue
            stamp = stamps.get(f"{name}|{key}")
            if isinstance(stamp, (int, float)) and now - stamp < TTL_SECONDS:
                kept[key] = value
                fresh_stamps[f"{name}|{key}"] = stamp
                fresh += 1
        data[field] = kept
        save_json(path, data)
        print(
            f"{name}: kept {fixed} fixed-tag and {fresh} recent moving-tag entries, "
            f"dropped {len(entries) - len(kept)} moving ones older than "
            f"{TTL_SECONDS / 3600:g}h"
        )
    return fresh_stamps


def stamp(stamps: dict, now: float) -> dict:
    for name, field in FILES.items():
        data = load_json(CACHE_DIR / name)
        if not isinstance(data, dict) or not isinstance(data.get(field), dict):
            continue
        new = 0
        live = set()
        for key in data[field]:
            if is_fixed(key):
                continue
            skey = f"{name}|{key}"
            live.add(skey)
            if skey not in stamps:
                stamps[skey] = now
                new += 1
        # forget stamps for entries the cache no longer has
        for skey in [s for s in stamps if s.startswith(f"{name}|") and s not in live]:
            del stamps[skey]
        print(f"{name}: stamped {new} newly looked-up moving-tag entries")
    return stamps


def main() -> int:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    stamps = load_json(STAMPS)
    if not isinstance(stamps, dict):
        stamps = {}
    now = time.time()
    if "--stamp" in sys.argv[1:]:
        stamps = stamp(stamps, now)
    else:
        stamps = prune(stamps, now)
    save_json(STAMPS, stamps)
    return 0


if __name__ == "__main__":
    sys.exit(main())
