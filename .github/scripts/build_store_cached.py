#!/usr/bin/env python3
"""Run IceWhaleTech's build_appstore.py with its screenshot conversion cached.

build_appstore.py re-encodes every referenced PNG/JPEG (the screenshots) to
WebP on every run, one at a time, with Pillow's slowest setting. With ~800
screenshots that was most of the store build's time. This wrapper loads the
script as a module and wraps optimize_and_convert_image so a picture whose
bytes, settings and Pillow version are unchanged is copied from WEBP_CACHE
(.cache/webp, kept between runs by actions/cache in release-store.yml)
instead of being encoded again. The output is byte-for-byte what the script
made the first time.

Cache files no build used are deleted at the end, so the cache only holds the
current screenshots.

Usage: build_store_cached.py <path to build_appstore.py> [its arguments...]
"""
import hashlib
import importlib.util
import os
import shutil
import sys
from pathlib import Path

CACHE = Path(os.environ.get("WEBP_CACHE", ".cache/webp"))
CONVERTED = {".png", ".jpg", ".jpeg", ".bmp", ".tif", ".tiff"}


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__, file=sys.stderr)
        return 2
    script = Path(sys.argv[1]).resolve()
    sys.argv = [str(script)] + sys.argv[2:]

    spec = importlib.util.spec_from_file_location("build_appstore", script)
    mod = importlib.util.module_from_spec(spec)
    sys.modules["build_appstore"] = mod
    spec.loader.exec_module(mod)

    original = mod.optimize_and_convert_image
    if not mod.PILLOW_AVAILABLE:
        return mod.main() or 0

    import PIL
    CACHE.mkdir(parents=True, exist_ok=True)
    used: set[str] = set()
    stats = {"hit": 0, "miss": 0}

    def cached(src_path, dst_path, max_width=mod.MAX_IMAGE_WIDTH, quality=mod.WEBP_QUALITY):
        src_path, dst_path = Path(src_path), Path(dst_path)
        if src_path.suffix.lower() not in CONVERTED:
            return original(src_path, dst_path, max_width, quality)
        h = hashlib.sha256()
        h.update(f"v1|{PIL.__version__}|{max_width}|{quality}|".encode())
        h.update(src_path.read_bytes())
        key = h.hexdigest()
        hit = CACHE / f"{key}.webp"
        webp_path = dst_path.with_suffix(".webp")
        if hit.is_file():
            shutil.copyfile(hit, webp_path)
            used.add(hit.name)
            stats["hit"] += 1
            return webp_path.name
        name = original(src_path, dst_path, max_width, quality)
        stats["miss"] += 1
        if name == webp_path.name and webp_path.is_file():  # converted, not a fallback copy
            shutil.copyfile(webp_path, hit)
            used.add(hit.name)
        return name

    mod.optimize_and_convert_image = cached
    try:
        result = mod.main()
    finally:
        print(f"WebP cache: {stats['hit']} reused, {stats['miss']} converted")
    # Only prune after a build that succeeded, so a failed run cannot empty the cache.
    if result:
        return result
    removed = 0
    for f in CACHE.glob("*.webp"):
        if f.name not in used:
            f.unlink()
            removed += 1
    if removed:
        print(f"WebP cache: removed {removed} unused entries")
    return 0


if __name__ == "__main__":
    sys.exit(main())
