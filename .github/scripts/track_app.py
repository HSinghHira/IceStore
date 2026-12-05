#!/usr/bin/env python3
"""Let the daily bumper keep a plain third-party app current.

    python .github/scripts/track_app.py <app> [<app> ...]   # just track <app>
    python .github/scripts/track_app.py --all               # just track-all

Writes docker/<app>/VERSION holding the compose `version:` (the main image's
upstream tag, e.g. 6.3.1). A docker/<app>/ with only VERSION in it tells
update_upstream.py to bump the app's compose image: lines (see its docstring).
That VERSION is the upstream tag, not an IceStore x.y.z image version as in
all-in-one and wrapper apps.

An app is refused, with the reason, when:
  - it already has docker/<app>/ (a Dockerfile: all-in-one or wrapper; or
    other files), or is already tracked
  - its main image is IceStore's own (ghcr.io/hsinghhira/*), or not pinned to a
    tag (a digest, or no tag)
  - its tag is moving (latest, main, ... or no digits at all), or a short
    commit hash the bumper cannot put in order
  - `version:` is missing or is not the main image's tag
  - another image in the compose file has the same tag (the bumper finds the
    main image by its tag, so it would be ambiguous)
--all skips already tracked apps without listing them, and lists the apps with
a Dockerfile on one line. Exit code 1 when an app
named on the command line is refused.
"""
import argparse
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("pyyaml is missing: pip install pyyaml")

sys.path.insert(0, str(Path(__file__).resolve().parent))
import update_upstream as up  # noqa: E402  (same folder)

ROOT = Path(__file__).resolve().parents[2]
MOVING = {"latest", "main", "master", "stable", "nightly", "edge", "dev", "develop", "beta", "next", "release"}
SHORT_HASH = re.compile(r"^[0-9a-f]{6,12}$")
BUILT = "has a Dockerfile (all-in-one or wrapper app: bumped from its FROM lines)"


def reason_not_trackable(app):
    """None when the app can be tracked, else why not. 'tracked' when it already is."""
    d = ROOT / "docker" / app
    if (d / "Dockerfile").exists():
        return BUILT
    if d.is_dir():
        if [p.name for p in d.iterdir()] == ["VERSION"]:
            return "tracked"
        return f"docker/{app}/ already exists without a Dockerfile: {sorted(p.name for p in d.iterdir())}"
    f = ROOT / "Apps" / app / "docker-compose.yml"
    if not f.is_file():
        return f"no Apps/{app}/docker-compose.yml"
    data = yaml.safe_load(f.read_text(encoding="utf-8-sig")) or {}
    meta = data.get("x-casaos") or {}
    services = data.get("services") or {}
    image = str((services.get(meta.get("main")) or {}).get("image") or "")
    if image.lower().startswith("ghcr.io/hsinghhira/"):
        return f"main image {image} is IceStore's own"
    ref = up.split_ref(image)
    if not ref:
        return f"main image {image or '(none)'} is not pinned to a tag"
    tag = ref[1]
    if tag.lower() in MOVING or not up.pinned(tag):
        return f"main image tag '{tag}' is a moving tag"
    if SHORT_HASH.match(tag) and re.search(r"[a-f]", tag):
        return f"main image tag '{tag}' is a short commit hash, which the bumper cannot order"
    version = meta.get("version")
    if version in (None, ""):
        return "x-casaos has no version:"
    short = up.COMMIT_RE.match(tag) and len(str(version)) >= 7 and tag.startswith(str(version))
    if str(version) != tag and not short:
        return f"version: '{version}' is not the main image's tag '{tag}' ({image})"
    others = [str(s.get("image")) for s in services.values() if isinstance(s, dict)
              and (r := up.split_ref(str(s.get("image") or ""))) and r[1] == tag and r[0] != ref[0]]
    if others:
        return f"another image has the same tag as the main image ({', '.join(others)})"
    return None


def track(app):
    why = reason_not_trackable(app)
    if why:
        return why
    data = yaml.safe_load((ROOT / "Apps" / app / "docker-compose.yml").read_text(encoding="utf-8-sig"))
    meta = data["x-casaos"]
    tag = up.split_ref(str(data["services"][meta["main"]]["image"]))[1]
    d = ROOT / "docker" / app
    d.mkdir(parents=True)
    (d / "VERSION").write_text(tag + "\n", encoding="utf-8", newline="\n")
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("apps", nargs="*")
    ap.add_argument("--all", action="store_true", help="every app that has no docker/<app>/ yet")
    args = ap.parse_args()
    if not args.apps and not args.all:
        ap.error("name an app, or --all")
    apps = sorted(p.name for p in (ROOT / "Apps").iterdir() if p.is_dir()) if args.all else args.apps

    done, skipped, built = [], [], []
    for app in apps:
        if not (ROOT / "Apps" / app).is_dir():
            skipped.append((app, f"no Apps/{app}/ folder"))
            continue
        why = track(app)
        if why == "tracked" and args.all:
            continue
        if why == BUILT and args.all:
            built.append(app)
            continue
        if why:
            skipped.append((app, "already tracked" if why == "tracked" else why))
        else:
            done.append(app)

    for app in done:
        print(f"tracked  {app}: docker/{app}/VERSION = "
              f"{(ROOT / 'docker' / app / 'VERSION').read_text(encoding='utf-8').strip()}")
    for app, why in skipped:
        print(f"skipped  {app}: {why}")
    if built:
        print(f"skipped  {len(built)} app(s) that have a Dockerfile (bumped from their FROM lines): {' '.join(built)}")
    print(f"\n{len(done)} tracked, {len(skipped) + len(built)} skipped")
    return 1 if skipped and not args.all else 0


if __name__ == "__main__":
    sys.exit(main())
