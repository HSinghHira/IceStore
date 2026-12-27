#!/usr/bin/env python3
"""Bump the upstream images of IceStore apps.

Two kinds of app are kept current:
  - all-in-one and wrapper apps: docker/<app>/Dockerfile. Its pinned
    `FROM image:tag` lines are bumped, and the app's image is rebuilt.
  - tracked third-party apps: docker/<app>/ holds only a VERSION file (made by
    `just track <app>`). The `image:` lines in Apps/<app>/docker-compose.yml
    are bumped in place; there is nothing to build.

docker/<app>/VERSION means something different for each:
  - all-in-one / wrapper: IceStore's own x.y.z version of the image it builds
    (ghcr.io/hsinghhira/<app>:1.0.3). Raised by one patch on every bump.
  - tracked: the main image's current upstream tag, the same value as
    `version:` in the compose x-casaos (6.3.1, v1.2.3, 20.0-20261015, ...).
    The main image is the image of the x-casaos `main:` service; its tag must
    equal VERSION (or the app is skipped with a warning). On a bump VERSION
    becomes its new tag.

Each pinned tag (a FROM line, or a tracked app's image: line) is checked
against its registry. A newer tag is taken only when it has the same shape as
the current one (0.19.2 -> 0.19.3, v1.31.4 -> v1.32.0, RELEASE.<date> -> a later
date), so betas, nightlies and `latest` are never picked up. Tags with no digits
(debian:trixie-slim) are base images and are left alone.

Images that only publish `latest` plus one tag per git commit (ghcr.io/ente/*)
are pinned to a 40-character commit tag, or a `sha-<short sha>` tag
(ghcr.io/benno93/*). Those follow `latest`: when `latest`
points somewhere else, the line moves to the commit tag with the same digest.
For them, `version:` in the compose file may be the first 7 characters of the
main image's commit tag.

To keep an image where it is, put this comment on the line above its FROM
(or, in a tracked app's compose file, above its image: line):
    # auto-update: hold
To take newer tags only while the first number stays the same (odoo
20.0-20261015 -> 20.0-20261101, never 21.0-...), put this one there instead:
    # auto-update: keep-major
To take newer tags only while the first two numbers stay the same (php
8.5.12 -> 8.5.13, never 8.6.0), use:
    # auto-update: keep-minor

When something changes in an all-in-one / wrapper app, this also:
  - raises the patch number in docker/<app>/VERSION (the image's x.y.z tag;
    it lives there, not in build-<app>.yml, because GITHUB_TOKEN may not push
    changes to workflow files)
  - in Apps/<app>/docker-compose.yml: sets `version:` when the main image moved
    (the FROM line whose tag equals the current `version:`), sets `update_at:`
    to today, adds a release-notes line and refreshes "<image> <tag>" mentions
It does not move a compose pin (image: ghcr.io/hsinghhira/<app>:1.2.3): the
build does that with move_pin.sh once the new image is pushed, so a failed
build never points installs at a missing tag.

When something changes in a tracked app, this:
  - rewrites the image: lines in Apps/<app>/docker-compose.yml as text (no YAML
    reformatting). Other services' pinned tags (databases, redis, ...) are
    bumped by the same rules.
  - sets docker/<app>/VERSION and `version:` to the main image's new tag
    (other images never change `version:`), sets `update_at:`, adds a
    release-notes line and refreshes "<image> <tag>" mentions, as above.
No build and no move_pin.sh: the store release is enough.

Usage: update_upstream.py [--write] [--repo DIR]
Without --write it only prints what it would change. With GITHUB_OUTPUT set it
writes `apps=<every changed app>`, `builds=<changed apps that have a
Dockerfile, to rebuild>` (both space separated) and `summary=<one line>` there.
"""

import argparse
import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

# image: lines, unquoted or quoted (the checker allows no trailing comments).
IMAGE_RE = re.compile(r"""^(\s*image:\s*)(["']?)([^\s"'#]+)\2(\s*)$""")
# x-casaos version: / update_at:, double-, single- or unquoted.
META_RE = r"""^(  {key}:\s*)(["']?)([^"'\s#]*)\2[ \t]*$"""
FROM_RE = re.compile(r"^(FROM\s+(?:--platform=\S+\s+)?)(\S+?):([^\s@]+)(\s.*)?$")
HOLD_RE = re.compile(r"#\s*auto-update:\s*hold", re.I)
# keep-major keeps the first number of the tag, keep-minor the first two.
KEEP_RE = re.compile(r"#\s*auto-update:\s*keep-(major|minor)", re.I)
NUM_RE = re.compile(r"\d+")
# Per-commit tags: a full 40-character sha (ghcr.io/ente/*) or the
# `sha-<short sha>` tags docker/metadata-action makes. Both follow `latest`.
COMMIT_RE = re.compile(r"^(?:[0-9a-f]{40}|sha-[0-9a-f]{7,40})$")
MANIFEST_TYPES = ", ".join([
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json",
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json",
])


# ---------------------------------------------------------------- registry ---

def split_image(image):
    """'appflowyinc/gotrue' -> ('registry-1.docker.io', 'appflowyinc/gotrue')."""
    first, _, rest = image.partition("/")
    if first in ("docker.io", "index.docker.io") and rest:  # Docker Hub's API host is registry-1
        return split_image(rest)
    if rest and ("." in first or ":" in first or first == "localhost"):
        return first, rest
    if not rest:
        return "registry-1.docker.io", "library/" + image
    return "registry-1.docker.io", image


def http_get(url, token=None):
    req = urllib.request.Request(url, headers={"Accept": "application/json"})
    if token:
        req.add_header("Authorization", "Bearer " + token)
    return urllib.request.urlopen(req, timeout=30)


def get_token(registry, repo):
    """Anonymous pull token, found from the registry's WWW-Authenticate header."""
    try:
        http_get(f"https://{registry}/v2/")
        return None
    except urllib.error.HTTPError as e:
        challenge = e.headers.get("WWW-Authenticate", "")
    params = dict(re.findall(r'(\w+)="([^"]*)"', challenge))
    if "realm" not in params:
        return None
    query = {"scope": f"repository:{repo}:pull"}
    if "service" in params:
        query["service"] = params["service"]
    with http_get(params["realm"] + "?" + urllib.parse.urlencode(query)) as r:
        data = json.load(r)
    return data.get("token") or data.get("access_token")


def list_tags(image):
    registry, repo = split_image(image)
    token = get_token(registry, repo)
    url = f"https://{registry}/v2/{repo}/tags/list?n=1000"
    tags = []
    while url:
        with http_get(url, token) as r:
            tags += json.load(r).get("tags") or []
            link = r.headers.get("Link", "")
        m = re.search(r"<([^>]+)>", link)
        url = urllib.parse.urljoin(f"https://{registry}", m.group(1)) if m else None
    return tags


def digest(registry, repo, tag, token):
    req = urllib.request.Request(f"https://{registry}/v2/{repo}/manifests/{tag}", method="HEAD",
                                 headers={"Accept": MANIFEST_TYPES})
    if token:
        req.add_header("Authorization", "Bearer " + token)
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.headers.get("Docker-Content-Digest")


def architectures(image, tag):
    """The set of architectures image:tag is published for (amd64, arm64, ...)."""
    registry, repo = split_image(image)
    token = get_token(registry, repo)
    req = urllib.request.Request(f"https://{registry}/v2/{repo}/manifests/{tag}",
                                 headers={"Accept": MANIFEST_TYPES})
    if token:
        req.add_header("Authorization", "Bearer " + token)
    with urllib.request.urlopen(req, timeout=30) as r:
        data = json.load(r)
    if "manifests" in data:  # index / manifest list
        return {m["platform"]["architecture"] for m in data["manifests"]
                if (m.get("platform") or {}).get("architecture") not in (None, "unknown")}
    blob = (data.get("config") or {}).get("digest")  # single-platform image: read its config
    if not blob:
        return set()
    with http_get(f"https://{registry}/v2/{repo}/blobs/{blob}", token) as r:
        return {json.load(r).get("architecture")} - {None}


def covers(image, tag, archs):
    """True when image:tag is published for every architecture in archs."""
    if not archs:
        return True
    missing = set(archs) - architectures(image, tag)
    if missing:
        print(f"  skip  {image}:{tag} (no {', '.join(sorted(missing))} image)")
    return not missing


def follow_latest(image, current):
    """For commit-tagged images: the commit tag `latest` points at, if it moved."""
    registry, repo = split_image(image)
    token = get_token(registry, repo)
    target = digest(registry, repo, "latest", token)
    if not target or digest(registry, repo, current, token) == target:
        return None
    for tag in reversed(list_tags(image)):
        if tag != current and COMMIT_RE.match(tag) and digest(registry, repo, tag, token) == target:
            return tag
    raise RuntimeError("no commit tag has the same digest as latest")


# -------------------------------------------------------------------- tags ---

def shape(tag):
    """Regex that matches tags laid out like `tag`, with any numbers."""
    return re.compile("^" + r"\d+".join(re.escape(p) for p in NUM_RE.split(tag)) + "$")


def key(tag):
    return tuple(int(n) for n in NUM_RE.findall(tag))


def newest(image, current, keep=0, archs=()):
    """keep: how many leading numbers must stay the same (0 = any newer tag).
    archs: architectures the app declares; a newer tag that lacks one of them
    is passed over (the store build rejects it), and the next newest is tried."""
    pattern = shape(current)
    candidates = [t for t in list_tags(image) if pattern.match(t) and key(t) > key(current)]
    if keep:
        candidates = [t for t in candidates if key(t)[:keep] == key(current)[:keep]]
    for tag in sorted(candidates, key=key, reverse=True)[:10]:
        if covers(image, tag, archs):
            return tag
    return None


# ------------------------------------------------------------------- files ---

_LOOKUPS = {}  # (image, tag, keep, archs) -> new tag or None; images shared by several apps are listed once


def pinned(tag):
    return bool(NUM_RE.search(tag)) and tag != "latest"


def next_tag(image, tag, prev_line, archs=()):
    """The tag to move to, or None. prev_line may hold an `# auto-update:` comment.
    archs: the app's x-casaos architectures, which the new tag must provide."""
    if HOLD_RE.search(prev_line or ""):
        print(f"  hold  {image}:{tag}")
        return None
    m = KEEP_RE.search(prev_line or "")
    keep = {"major": 1, "minor": 2}[m.group(1).lower()] if m else 0
    archs = tuple(sorted(archs))
    if (image, tag, keep, archs) not in _LOOKUPS:
        try:
            if COMMIT_RE.match(tag):
                new = follow_latest(image, tag)
                if new and not covers(image, new, archs):
                    new = None
            else:
                new = newest(image, tag, keep, archs)
            _LOOKUPS[image, tag, keep, archs] = new
        except Exception as e:  # one bad registry should not stop the others
            warn(f"{image}: could not list tags ({e})")
            return None
    new = _LOOKUPS[image, tag, keep, archs]
    print(f"  bump  {image}: {tag} -> {new}" if new else f"  ok    {image}:{tag}")
    return new


def update_dockerfile(path, archs=()):
    """Return [(image, old, new)] and the new text."""
    lines = path.read_text(encoding="utf-8").splitlines(keepends=True)
    changes = []
    for i, line in enumerate(lines):
        m = FROM_RE.match(line.rstrip("\n"))
        if not m:
            continue
        prefix, image, tag, rest = m.group(1), m.group(2), m.group(3), m.group(4) or ""
        if not pinned(tag):
            continue
        new = next_tag(image, tag, lines[i - 1] if i > 0 else "", archs)
        if new:
            lines[i] = f"{prefix}{image}:{new}{rest}\n"
            changes.append((image, tag, new))
    return changes, "".join(lines)


def warn(msg):
    """A warning in the log, and on the workflow run's summary page in GitHub Actions."""
    print(f"  WARN  {msg}", file=sys.stderr)
    if os.environ.get("GITHUB_ACTIONS") == "true":
        print(f"::warning::{msg}", flush=True)


def main_image(text):
    """(image, tag) of the x-casaos `main:` service, or None when it is not pinned to a tag."""
    import yaml
    data = yaml.safe_load(text) or {}
    services = data.get("services") or {}
    svc = services.get((data.get("x-casaos") or {}).get("main")) or {}
    return split_ref(str(svc.get("image") or ""))


def declared_archs(text):
    """The x-casaos architectures: list of a compose file, as a tuple."""
    import yaml
    try:
        data = yaml.safe_load(text) or {}
    except yaml.YAMLError:
        return ()
    return tuple(str(a) for a in ((data.get("x-casaos") or {}).get("architectures") or []))


def split_ref(ref):
    """'postgres:17.6' -> ('postgres', '17.6'); None for digests and untagged images."""
    if "@" in ref or ":" not in ref.rsplit("/", 1)[-1]:
        return None
    return tuple(ref.rsplit(":", 1))


def update_compose_images(text, main, archs=()):
    """For a tracked app: bump its compose image: lines in place.

    main is (image, tag) of the x-casaos `main:` service's image. Returns
    (changes, new_text): changes is [(image, old, new)] with the main image first.
    IceStore's own ghcr.io/hsinghhira/* images are left alone.
    """
    lines = text.splitlines(keepends=True)
    changes = []
    for i, line in enumerate(lines):
        body = line.rstrip("\r\n")
        m = IMAGE_RE.match(body)
        ref = split_ref(m.group(3)) if m else None
        if not ref:
            continue
        image, tag = ref
        if image.lower().startswith("ghcr.io/hsinghhira/"):
            continue
        is_main = (image, tag) == main
        if not pinned(tag):
            continue
        new = next_tag(image, tag, lines[i - 1] if i > 0 else "", archs)
        if new:
            q = m.group(2)
            lines[i] = f"{m.group(1)}{q}{image}:{new}{q}{m.group(4)}{line[len(body):]}"
            if (image, tag, new) not in changes:
                changes.insert(0, (image, tag, new)) if is_main else changes.append((image, tag, new))
    return changes, "".join(lines)


def bump_version(text):
    """'1.0.3' -> '1.0.4'. None when the file does not hold x.y.z."""
    m = re.fullmatch(r"\s*(\d+)\.(\d+)\.(\d+)\s*", text)
    if not m:
        return None
    major, minor, patch = m.groups()
    return f"{major}.{minor}.{int(patch) + 1}"


def update_compose(text, changes, today, main=None):
    """main: (image, old tag) of the only image that may set `version:` (tracked
    apps); None lets the first change whose old tag equals `version:` set it."""
    version_re = re.compile(META_RE.format(key="version"), re.M)
    m = version_re.search(text)
    current_version = m.group(3) if m else None
    for image, old, new in changes:
        short = (COMMIT_RE.match(old) and current_version and len(current_version) >= 7
                 and old.startswith(current_version))
        if (old == current_version or short) and (main is None or (image, old) == main):
            value = new[:len(current_version)] if short else new
            text = version_re.sub(lambda m: f'{m.group(1)}"{value}"', text, count=1)
            current_version = None
        pairs = [(old, new)] + ([(old[:7], new[:7])] if COMMIT_RE.match(old) else [])
        for name in {image, image.rsplit("/", 1)[-1]}:
            for o, n in pairs:
                text = re.sub(rf"(?<![\w/.-]){re.escape(name)} {re.escape(o)}(?![\w.])", f"{name} {n}", text)
    text = re.sub(META_RE.format(key="update_at"), lambda m: f'{m.group(1)}"{today}"', text, count=1, flags=re.M)
    def show(tag):
        return tag[:7] if COMMIT_RE.match(tag) else tag
    note = "Updated " + ", ".join(f"{i.rsplit('/', 1)[-1]} {show(o)} to {show(n)}" for i, o, n in changes)
    text = re.sub(r"^(  release_notes:\n    en_US: \|-?\n)", rf"\g<1>      - {note}\n", text, count=1, flags=re.M)
    return text, note


# -------------------------------------------------------------------- main ---

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", default=".")
    ap.add_argument("--write", action="store_true")
    args = ap.parse_args()
    repo = Path(args.repo)
    today = datetime.date.today().isoformat()

    changed, builds, notes = [], [], []
    for dockerfile in sorted(repo.glob("docker/*/Dockerfile")):
        app = dockerfile.parent.name
        print(f"{app}:")
        compose = repo / "Apps" / app / "docker-compose.yml"
        archs = declared_archs(compose.read_text(encoding="utf-8")) if compose.exists() else ()
        changes, new_dockerfile = update_dockerfile(dockerfile, archs)
        if not changes:
            continue
        version_file = dockerfile.parent / "VERSION"
        new_version = bump_version(version_file.read_text(encoding="utf-8")) if version_file.exists() else None
        if not new_version:
            sys.exit(f"{version_file}: missing or not x.y.z, so the image version cannot be raised")
        new_compose, note = update_compose(compose.read_text(encoding="utf-8"), changes, today)
        changed.append(app)
        builds.append(app)
        notes.append(f"{app}: {note.removeprefix('Updated ')}")
        if args.write:
            dockerfile.write_text(new_dockerfile, encoding="utf-8")
            version_file.write_text(new_version + "\n", encoding="utf-8", newline="\n")
            compose.write_text(new_compose, encoding="utf-8")

    # Tracked third-party apps: docker/<app>/ holds only VERSION (the main image's tag).
    for version_file in sorted(repo.glob("docker/*/VERSION")):
        if (version_file.parent / "Dockerfile").exists():
            continue
        app = version_file.parent.name
        print(f"{app} (tracked):")
        extra = sorted(p.name for p in version_file.parent.iterdir() if p.name != "VERSION")
        if extra:  # the checker rejects this folder, so a bump would only fail the release
            warn(f"{app}: docker/{app}/ has VERSION and also {extra}; a tracked app holds only VERSION. Skipped")
            continue
        compose = repo / "Apps" / app / "docker-compose.yml"
        if not compose.exists():
            warn(f"{app}: docker/{app}/VERSION but no {compose}")
            continue
        version = version_file.read_text(encoding="utf-8").strip()
        old_compose = compose.read_text(encoding="utf-8")
        main = main_image(old_compose)
        if main is None or main[1] != version:
            warn(f"{app}: the x-casaos main: service's image is {':'.join(main) if main else 'not pinned'}, "
                 f"not tagged {version!r} (docker/{app}/VERSION). Skipped")
            continue
        changes, new_text = update_compose_images(old_compose, main, declared_archs(old_compose))
        if not changes:
            continue
        new_compose, note = update_compose(new_text, changes, today, main=main)
        new_version = next((new for image, old, new in changes if (image, old) == main), None)
        changed.append(app)
        notes.append(f"{app}: {note.removeprefix('Updated ')}")
        if args.write:
            compose.write_text(new_compose, encoding="utf-8")
            if new_version:
                try:
                    version_file.write_text(new_version + "\n", encoding="utf-8", newline="\n")
                except OSError:  # keep compose and VERSION in step, or the next run cannot find the main image
                    compose.write_text(old_compose, encoding="utf-8")
                    raise

    summary = "; ".join(notes) if notes else "no upstream updates"
    print("\n" + summary)
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
            f.write(f"apps={' '.join(changed)}\nbuilds={' '.join(builds)}\nsummary={summary}\n")


if __name__ == "__main__":
    main()
