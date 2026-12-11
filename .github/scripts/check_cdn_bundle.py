#!/usr/bin/env python3
"""Check the store copy that release-store.yml publishes to the `cdn` branch.

Usage: check_cdn_bundle.py <bundle dir> --base-url <jsDelivr base>

The bundle is build_appstore.py's output for the jsDelivr base URL plus
store.zip and latest.zip. Nothing is published unless every check here
passes (the publish job only runs after the build job succeeded):

- store.json, index.json, store.zip and latest.zip are there;
- every .json file parses;
- index.json's base_url is the jsDelivr base, and every compose_url,
  meta_url, icon and thumbnail it lists is a file in the bundle;
- every meta.json screenshot is a file in the bundle;
- no address ZimaOS fetches by itself (index.json base_url, the paths above,
  x-casaos.icon in the composes) points at the website: those are the
  requests Cloudflare can answer with a browser check (HTTP 403). Links in
  app descriptions are for people and stay on the website;
- both zips open and hold Apps/<app>/docker-compose.yml files, and
  latest.zip is the same file as store.zip.

Files over jsDelivr's 20 MB per-file limit only get a warning: they are
still published, and raw.githubusercontent.com serves them from the branch.
"""
import argparse
import hashlib
import json
import re
import sys
import zipfile
from pathlib import Path

JSDELIVR_FILE_LIMIT = 20 * 1024 * 1024
WEBSITE = "icestore.hsinghhira.me"
ICON_RE = re.compile(r"^\s*icon:\s*(\S+)\s*$", re.M)

errors: list[str] = []
warnings: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)
    print(f"::error::{msg}")


def warn(msg: str) -> None:
    warnings.append(msg)
    print(f"::warning::{msg}")


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def local(bundle: Path, url_path: str, what: str) -> None:
    """A relative store path ("/apps/x/meta.json") must be a file in the bundle."""
    if not url_path:
        return
    if "://" in url_path:
        if WEBSITE in url_path:
            err(f"{what} points at the website: {url_path}")
        return
    if not (bundle / url_path.lstrip("/")).is_file():
        err(f"{what} is not in the bundle: {url_path}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("bundle")
    ap.add_argument("--base-url", required=True)
    args = ap.parse_args()
    bundle = Path(args.bundle)
    base = args.base_url.rstrip("/")

    for name in ("store.json", "index.json", "store.zip", "latest.zip"):
        if not (bundle / name).is_file():
            err(f"{name} is missing from the CDN bundle")
    if errors:
        return 1

    parsed = {}
    for path in sorted(bundle.rglob("*.json")):
        try:
            parsed[path] = json.loads(path.read_text(encoding="utf-8"))
        except (ValueError, UnicodeDecodeError) as e:
            err(f"{path.relative_to(bundle)} is not valid JSON: {e}")

    store = parsed.get(bundle / "store.json", {})
    if not store.get("store_id"):
        err("store.json has no store_id")

    index_files = [p for p in parsed if p.parent == bundle and re.fullmatch(r"index(\.[\w-]+)?\.json", p.name)]
    apps = 0
    for path in index_files:
        data = parsed[path]
        if path.name == "index.json":
            if data.get("base_url", "").rstrip("/") != base:
                err(f"index.json base_url is {data.get('base_url')!r}, expected {base!r}")
            apps = len(data.get("apps", []))
            if apps == 0 or data.get("app_count") != apps:
                err(f"index.json lists {apps} apps but app_count is {data.get('app_count')}")
        for app in data.get("apps", []):
            app_id = app.get("id", "?")
            for key in ("compose_url", "meta_url", "icon", "thumbnail"):
                local(bundle, app.get(key, ""), f"{path.name} {app_id} {key}")

    for path, data in parsed.items():
        if path.name != "meta.json":
            continue
        rel = path.parent.relative_to(bundle)
        for key in ("icon", "thumbnail"):
            if isinstance(data.get(key), str):
                local(bundle, data[key], f"{rel}/meta.json {key}")
        for shot in data.get("screenshot_link", []) or []:
            if isinstance(shot, str):
                local(bundle, shot, f"{rel}/meta.json screenshot")

    composes = list((bundle / "apps").glob("*/docker-compose*.yml"))
    if not composes:
        err("the bundle has no apps/<id>/docker-compose.yml files")
    for path in composes:
        for icon in ICON_RE.findall(path.read_text(encoding="utf-8")):
            if WEBSITE in icon:
                err(f"{path.relative_to(bundle)} icon points at the website: {icon}")

    for name in ("store.zip", "latest.zip"):
        try:
            with zipfile.ZipFile(bundle / name) as z:
                bad = z.testzip()
                if bad:
                    err(f"{name} is damaged at {bad}")
                n = sum(1 for f in z.namelist() if re.fullmatch(r"Apps/[^/]+/docker-compose\.ya?ml", f))
                if n == 0:
                    err(f"{name} holds no Apps/<app>/docker-compose.yml")
                elif n != apps:
                    warn(f"{name} holds {n} app composes, index.json lists {apps} apps")
        except zipfile.BadZipFile as e:
            err(f"{name} is not a zip file: {e}")
    if sha256(bundle / "store.zip") != sha256(bundle / "latest.zip"):
        err("latest.zip is not the same file as store.zip")

    for path in bundle.rglob("*"):
        if path.is_file() and path.stat().st_size > JSDELIVR_FILE_LIMIT:
            size = path.stat().st_size / 1024 / 1024
            warn(f"{path.relative_to(bundle)} is {size:.1f} MB, over jsDelivr's 20 MB file limit: "
                 "jsDelivr will not serve it; raw.githubusercontent.com serves it from the cdn branch")

    files = sum(1 for p in bundle.rglob("*") if p.is_file())
    print(f"CDN bundle: {files} files, {apps} apps, {len(errors)} error(s), {len(warnings)} warning(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
