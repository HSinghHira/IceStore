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
  latest.zip is the same file as store.zip;
- every one-app store (one/<folder>/, made by one_app_stores.py) has its
  store.json with its own store_id, an index.json with that one app and
  its own folder as base_url (<base>/one/<folder>: ZimaOS fetches the
  store from base_url, so the full store's base_url would add every app),
  whose files are in that folder, a metadata.tar.gz that
  matches metadata.sha256, and a store.zip that holds Apps/<folder>/ only.

Files over jsDelivr's 20 MB per-file limit only get a warning: they are
still published, and raw.githubusercontent.com serves them from the branch.
"""
import argparse
import hashlib
import json
import re
import sys
import tarfile
import zipfile
from pathlib import Path

JSDELIVR_FILE_LIMIT = 20 * 1024 * 1024
WEBSITE = "icestore.app"
# Match the host, not a substring: app ids such as com.icestore.appflowy
# contain "icestore.app" too.
WEBSITE_RE = re.compile(r"^https?://(?:www\.)?icestore\.app(?:[:/]|$)", re.I)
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
        if WEBSITE_RE.match(url_path):
            err(f"{what} points at the website: {url_path}")
        return
    if not (bundle / url_path.lstrip("/")).is_file():
        err(f"{what} is not in the bundle: {url_path}")


def check_small_store(bundle: Path, d: Path, where: str, base: str, parsed: dict,
                      main_ids: set, store_ids: set, folders: list[str] | None) -> None:
    """One store in one/<app>/ or bundles/<id>/. folders: the Apps/ folders it must hold
    (None: whatever it lists, as long as there are 2 or more)."""
    names = ("store.json", "index.json", "metadata.tar.gz", "metadata.sha256", "store.zip")
    if any(not (d / n).is_file() for n in names):
        err(f"{where} is missing one of {', '.join(names)}")
        return
    store, index = parsed.get(d / "store.json", {}), parsed.get(d / "index.json", {})
    sid = store.get("store_id", "")
    if not sid or sid in store_ids:
        err(f"{where}/store.json store_id {sid!r} is empty or not unique")
    store_ids.add(sid)
    own = f"{base}/{where}"
    if index.get("base_url", "").rstrip("/") != own:
        err(f"{where}/index.json base_url is {index.get('base_url')!r}, expected {own!r}")
    apps = index.get("apps", [])
    ids = [a.get("id", "") for a in apps]
    if folders is None:
        folders = [i.removeprefix("com.icestore.") for i in ids]
        if len(ids) < 2:
            err(f"{where}/index.json should list 2 or more apps")
    if index.get("app_count") != len(apps) or sorted(ids) != sorted(f"com.icestore.{f}" for f in folders):
        err(f"{where}/index.json lists {ids[:3]}, expected the apps of {folders[:3]}")
        return
    for app in apps:
        if app.get("id") not in main_ids:
            err(f"{where}/index.json lists {app.get('id')!r}, which index.json does not")
        for key in ("compose_url", "meta_url", "icon", "thumbnail"):
            local(d, app.get(key, ""), f"{where}/index.json {key}")
        meta_path = d / app.get("meta_url", "").lstrip("/")
        if meta_path.is_file():
            try:
                shots = json.loads(meta_path.read_text(encoding="utf-8")).get("screenshot_link") or []
            except ValueError:
                shots = []
                err(f"{where}{app.get('meta_url')} is not valid JSON")
            for shot in shots:
                local(d, shot, f"{where}{app.get('meta_url')} screenshot")
    want = (d / "metadata.sha256").read_text(encoding="utf-8").split()[:1]
    if want != [sha256(d / "metadata.tar.gz")]:
        err(f"{where}/metadata.sha256 does not match metadata.tar.gz")
    try:
        with tarfile.open(d / "metadata.tar.gz") as t:
            inside = set(t.getnames())
        if not {"store.json", "index.json", *(f"apps/{i}/docker-compose.yml" for i in ids)} <= inside:
            err(f"{where}/metadata.tar.gz is missing store.json, index.json or an app's compose")
    except tarfile.TarError as e:
        err(f"{where}/metadata.tar.gz does not open: {e}")
    try:
        with zipfile.ZipFile(d / "store.zip") as z:
            if z.testzip():
                err(f"{where}/store.zip is damaged")
            composes = sorted(f for f in z.namelist() if re.fullmatch(r"Apps/[^/]+/docker-compose\.ya?ml", f))
            if composes != sorted(f"Apps/{f}/docker-compose.yml" for f in folders):
                err(f"{where}/store.zip should hold the composes of {folders[:3]}, holds {composes[:3]}")
    except zipfile.BadZipFile as e:
        err(f"{where}/store.zip is not a zip file: {e}")


def check_one_app_stores(bundle: Path, base: str, parsed: dict) -> None:
    """one/<app>/ (one per app) and bundles/<id>/ (one per bundle in site/bundles.json)."""
    main_ids = {a.get("id") for a in parsed.get(bundle / "index.json", {}).get("apps", [])}
    store_ids: set[str] = set()
    root = bundle / "one"
    if not root.is_dir():
        err("one/ is missing: one_app_stores.py made no one-app stores")
        return
    dirs = sorted(p for p in root.iterdir() if p.is_dir())
    for d in dirs:
        check_small_store(bundle, d, f"one/{d.name}", base, parsed, main_ids, store_ids, [d.name])
    if len(dirs) != len(main_ids):
        warn(f"{len(dirs)} one-app stores for {len(main_ids)} apps in index.json")
    print(f"one-app stores: {len(dirs)} checked")
    broot = bundle / "bundles"
    bdirs = sorted(p for p in broot.iterdir() if p.is_dir()) if broot.is_dir() else []
    for d in bdirs:
        check_small_store(bundle, d, f"bundles/{d.name}", base, parsed, main_ids, store_ids, None)
    print(f"bundle stores: {len(bdirs)} checked")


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
            if WEBSITE_RE.match(icon):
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

    check_one_app_stores(bundle, base, parsed)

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
