#!/usr/bin/env python3
"""Make a small store for every app, holding only that app.

Usage: one_app_stores.py <bundle dir> --repo <repo root> --base-url <base>

<bundle dir> is build_appstore.py's output (store.json, index.json,
apps/<id>/...) for <base>, the address the bundle is served from. For each
Apps/<folder>/ in the repo this writes, inside the bundle:

  one/<folder>/store.json         ZimaOS: register this link
  one/<folder>/index.json         the one app; its base_url is <base>, so the
                                  app's compose, meta, icon and screenshots
                                  are the full store's files under apps/<id>/
                                  (nothing is copied twice)
  one/<folder>/metadata.tar.gz    store.json, index.json and the app's compose
  one/<folder>/metadata.sha256    and meta files, like the full store's bundle
  one/<folder>/store.zip          CasaOS, ReCasaOS, Homeio: Apps/<folder>/ only

Each one-app store has its own store_id (com.icestore.one.<folder>), because
ZimaOS keeps stores apart by store_id: the same app from IceStore and from
its one-app store are two separate stores to it.

Every file is byte-for-byte the same between builds when the app has not
changed (fixed zip and tar times, index.json updated_at taken from the app's
last commit), so publish_cdn.sh sees only the apps that really changed, and
cdn_refresh.py purges only those from jsDelivr.
"""
import argparse
import gzip
import hashlib
import io
import json
import subprocess
import sys
import tarfile
import zipfile
from pathlib import Path

ZIP_TIME = (1980, 1, 1, 0, 0, 0)
SITE = "https://icestore.hsinghhira.me/"


def jdump(data) -> bytes:
    return json.dumps(data, ensure_ascii=False, indent=2).encode("utf-8")


def last_commits(repo: Path) -> dict[str, str]:
    """Apps/<folder> -> ISO time of the last commit that touched it (one git call)."""
    out = subprocess.run(
        ["git", "-C", str(repo), "log", "--format=@%cI", "--name-only", "--", "Apps"],
        capture_output=True, text=True, check=False,
    ).stdout
    seen: dict[str, str] = {}
    when = ""
    for line in out.splitlines():
        if line.startswith("@"):
            when = line[1:]
        elif line.startswith("Apps/"):
            parts = line.split("/")
            if len(parts) > 2 and parts[1] not in seen:
                seen[parts[1]] = when
    return seen


def utc(iso: str) -> str:
    from datetime import datetime, timezone
    return datetime.fromisoformat(iso).astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def write_zip(path: Path, root: Path, folder: str) -> None:
    """Apps/<folder>/ like store.zip has it: no screenshots, fixed times, sorted."""
    src = root / "Apps" / folder
    files = sorted(p for p in src.rglob("*") if p.is_file() and not p.name.startswith("screenshot-"))
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name in ("Apps/", f"Apps/{folder}/"):
            info = zipfile.ZipInfo(name, ZIP_TIME)
            info.external_attr = (0o40755 << 16) | 0x10
            z.writestr(info, b"")
        for p in files:
            info = zipfile.ZipInfo(p.relative_to(root).as_posix(), ZIP_TIME)
            info.external_attr = 0o644 << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, p.read_bytes())
    path.write_bytes(buf.getvalue())


def write_tar(path: Path, members: list[tuple[str, bytes]]) -> None:
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.PAX_FORMAT) as tar:
        for name, data in sorted(members):
            info = tarfile.TarInfo(name)
            info.size = len(data)
            info.mtime = 0
            info.mode = 0o644
            tar.addfile(info, io.BytesIO(data))
    out = io.BytesIO()
    with gzip.GzipFile(fileobj=out, mode="wb", mtime=0, filename="") as gz:
        gz.write(raw.getvalue())
    path.write_bytes(out.getvalue())


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("bundle")
    ap.add_argument("--repo", default=".")
    ap.add_argument("--base-url", required=True)
    args = ap.parse_args()
    bundle, repo = Path(args.bundle), Path(args.repo)
    base = args.base_url.rstrip("/")

    index = json.loads((bundle / "index.json").read_text(encoding="utf-8"))
    store = json.loads((bundle / "store.json").read_text(encoding="utf-8"))
    by_id = {a["id"]: a for a in index.get("apps", [])}
    dates = last_commits(repo)
    fallback = index.get("updated_at", "1970-01-01T00:00:00Z")
    out_root = bundle / "one"
    made = missing = 0

    for compose in sorted((repo / "Apps").glob("*/docker-compose.yml")):
        folder = compose.parent.name
        app_id = f"com.icestore.{folder}"   # the checker keeps x-casaos.id to this
        entry = by_id.get(app_id)
        if entry is None:
            missing += 1
            print(f"::warning::{folder}: {app_id} is not in index.json, no one-app store made")
            continue
        title = entry.get("title") or folder
        d = out_root / folder
        d.mkdir(parents=True, exist_ok=True)

        one_store = {
            "version": store.get("version", 2),
            "store_id": f"{store.get('store_id', 'com.icestore')}.one.{folder}",
            "name": f"{store.get('name', 'IceStore')}: {title}",
            "description": f"Only {title}, from IceStore. Add the full store for every app.",
            "maintainer": store.get("maintainer", ""),
            "url": f"{SITE}app/{folder}/",
        }
        one_index = {
            "version": index.get("version", 2),
            "updated_at": utc(dates[folder]) if folder in dates else fallback,
            "app_count": 1,
            "base_url": base,
            "apps": [entry],
        }
        store_b, index_b = jdump(one_store), jdump(one_index)
        (d / "store.json").write_bytes(store_b)
        (d / "index.json").write_bytes(index_b)

        members = [("store.json", store_b), ("index.json", index_b)]
        app_dir = bundle / "apps" / app_id
        for p in sorted(app_dir.iterdir()) if app_dir.is_dir() else []:
            if p.is_file() and p.suffix in (".json", ".yml", ".yaml"):
                members.append((f"apps/{app_id}/{p.name}", p.read_bytes()))
        write_tar(d / "metadata.tar.gz", members)
        digest = hashlib.sha256((d / "metadata.tar.gz").read_bytes()).hexdigest()
        (d / "metadata.sha256").write_text(f"{digest}  metadata.tar.gz\n", encoding="utf-8")

        write_zip(d / "store.zip", repo, folder)
        made += 1

    print(f"one-app stores: {made} made, {missing} skipped, in {out_root}")
    return 0 if made else 1


if __name__ == "__main__":
    sys.exit(main())
