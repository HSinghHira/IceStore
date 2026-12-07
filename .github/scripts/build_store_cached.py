#!/usr/bin/env python3
"""Run IceWhaleTech's build_appstore.py faster: cached screenshots, parallel lookups.

build_appstore.py handles the apps one at a time. For each app and each of its
architectures it asks the image's registry for the digest and the layer sizes,
one request after another, and re-encodes every PNG/JPEG screenshot to WebP.
This wrapper loads the script as a module and changes three things, without
changing what it writes:

1. Screenshots. optimize_and_convert_image is wrapped so a picture whose bytes,
   settings and Pillow version are unchanged is copied from WEBP_CACHE
   (.cache/webp, kept between runs by actions/cache) instead of being encoded
   again. The output is byte-for-byte what the script made the first time.

2. Registry lookups. Before the script's own loop, every (image, architecture)
   pair of every app that is not in the cache yet is looked up with the
   script's own functions, LOOKUP_WORKERS at a time. The loop then finds them
   all in the cache. A lookup that fails here is simply tried again by the
   loop, which reports it the way it always did.

3. Cache size. The image caches are no longer started again every week (that
   cost a full lookup of ~1,000 images on the week's first build, and Docker
   Hub rate-limited it). Instead, after a build that succeeded, entries no app
   used are dropped, and so are WebP files no app used, so the caches only hold
   what the store needs. Moving tags still expire (prune_image_cache.py).

Usage: build_store_cached.py <path to build_appstore.py> [its arguments...]
"""
import hashlib
import importlib.util
import os
import shutil
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

CACHE = Path(os.environ.get("WEBP_CACHE", ".cache/webp"))
WORKERS = int(os.environ.get("LOOKUP_WORKERS", "12"))
CONVERTED = {".png", ".jpg", ".jpeg", ".bmp", ".tif", ".tiff"}


def arg_value(name: str) -> str | None:
    argv = sys.argv[1:]
    for i, a in enumerate(argv):
        if a == name and i + 1 < len(argv):
            return argv[i + 1]
        if a.startswith(name + "="):
            return a.split("=", 1)[1]
    return None


def cache_screenshots(mod, used: set[str], stats: dict) -> None:
    import PIL

    CACHE.mkdir(parents=True, exist_ok=True)
    original = mod.optimize_and_convert_image

    def cached(src_path, dst_path, max_width=mod.MAX_IMAGE_WIDTH, quality=mod.WEBP_QUALITY):
        src_path, dst_path = Path(src_path), Path(dst_path)
        if src_path.suffix.lower() not in CONVERTED:
            return original(src_path, dst_path, max_width, quality)
        h = hashlib.sha256()
        h.update(f"v1|{PIL.__version__}|{max_width}|{quality}|".encode())
        h.update(src_path.read_bytes())
        hit = CACHE / f"{h.hexdigest()}.webp"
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


def record_cache_keys(mod, used_keys: set[str]) -> None:
    """Remember every image cache key the build asks for (hit or miss)."""
    plain, digest = mod.get_cache_key, mod.get_digest_cache_key

    def get_cache_key(image_ref, architecture):
        key = plain(image_ref, architecture)
        used_keys.add(key)
        return key

    def get_digest_cache_key(image_ref, architecture):
        key = digest(image_ref, architecture)
        used_keys.add(key)
        return key

    mod.get_cache_key = get_cache_key
    mod.get_digest_cache_key = get_digest_cache_key


def prefetch(mod, source: Path) -> None:
    """Fill the digest and size caches for every app, WORKERS lookups at a time."""
    size_file = arg_value("--cache-file")
    digest_file = arg_value("--digest-cache-file")
    if not size_file or not digest_file:
        return
    mod.load_image_size_cache(Path(size_file).resolve())
    mod.load_digest_cache(Path(digest_file).resolve())

    pairs = set()
    for app_dir in sorted((source / "Apps").iterdir()):
        if not app_dir.is_dir():
            continue
        try:
            result = mod.parse_app(app_dir)
        except Exception:
            continue  # the build reports it
        if not result:
            continue
        _app_id, compose_data, _meta, xcasaos = result
        services = compose_data.get("services", {})
        if not isinstance(services, dict):
            continue
        for arch in mod.get_supported_architectures(xcasaos):
            for svc in services.values():
                image = svc.get("image") if isinstance(svc, dict) else None
                if isinstance(image, str) and image.strip():
                    pairs.add((image, arch))

    def needs_lookup(image, arch):
        parsed = mod.parse_image_reference(image)
        pinnable = "@" not in image and parsed and parsed.get("tag")
        if pinnable and mod.get_digest_cache_key(image, arch) not in mod.IMAGE_DIGEST_CACHE:
            return True
        pinned = mod.IMAGE_DIGEST_CACHE.get(mod.get_digest_cache_key(image, arch)) if pinnable else image
        return pinned is None or mod.get_cache_key(pinned, arch) not in mod.IMAGE_SIZE_CACHE

    todo = sorted(p for p in pairs if needs_lookup(*p))
    print(f"Image lookups: {len(pairs) - len(todo)} cached, {len(todo)} to look up ({WORKERS} at a time)")
    if not todo:
        return

    # The script saves the whole cache file after every lookup; with threads
    # that would race, so save once at the end instead.
    save_digest, save_size = mod.save_digest_cache, mod.save_image_size_cache
    mod.save_digest_cache = mod.save_image_size_cache = lambda: None

    def look_up(pair):
        image, arch = pair
        ref = image
        parsed = mod.parse_image_reference(image)
        if "@" not in image and parsed and parsed.get("tag"):
            try:
                ref = mod.resolve_image_to_digest(image, arch)
            except Exception:
                return False  # the build tries again and reports it
        try:
            key = mod.get_cache_key(ref, arch)
            if key not in mod.IMAGE_SIZE_CACHE:
                mod.update_image_size_cache_entry(ref, arch, mod.estimate_image_blob_descriptors(ref, arch))
        except Exception:
            return False
        return True

    started = time.monotonic()
    try:
        with ThreadPoolExecutor(max_workers=WORKERS) as pool:
            ok = sum(pool.map(look_up, todo))
    finally:
        mod.save_digest_cache, mod.save_image_size_cache = save_digest, save_size
        save_digest()
        save_size()
        # store/digest_cache.txt keeps the first digest seen per image; let the
        # build's own loop fill it in its usual order, not the threads' order.
        mod.DIGEST_CACHE_ENTRIES.clear()
    print(f"Image lookups: {ok} of {len(todo)} done in {time.monotonic() - started:.0f}s")


def drop_unused(mod, used_keys: set[str], used_webp: set[str] | None) -> None:
    for cache, save in ((mod.IMAGE_DIGEST_CACHE, mod.save_digest_cache),
                        (mod.IMAGE_SIZE_CACHE, mod.save_image_size_cache)):
        stale = [k for k in cache if k not in used_keys]
        for k in stale:
            del cache[k]
        if stale:
            save()
            print(f"Image cache: removed {len(stale)} entries no app uses")
    if used_webp is None:  # screenshots were not cached this run
        return
    removed = 0
    for f in CACHE.glob("*.webp"):
        if f.name not in used_webp:
            f.unlink()
            removed += 1
    if removed:
        print(f"WebP cache: removed {removed} unused entries")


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

    used_keys: set[str] = set()
    used_webp: set[str] = set()
    stats = {"hit": 0, "miss": 0}
    record_cache_keys(mod, used_keys)
    if mod.PILLOW_AVAILABLE:
        cache_screenshots(mod, used_webp, stats)
    prefetch(mod, Path(arg_value("--source") or ".").resolve())

    try:
        result = mod.main()
    finally:
        print(f"WebP cache: {stats['hit']} reused, {stats['miss']} converted")
    # Only prune after a build that succeeded, so a failed run cannot empty the caches.
    if result:
        return result
    drop_unused(mod, used_keys, used_webp if mod.PILLOW_AVAILABLE else None)
    return 0


if __name__ == "__main__":
    sys.exit(main())
