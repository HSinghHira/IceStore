#!/usr/bin/env python3
"""Check one IceStore app before pushing.

    python3 check_app.py <repo root> <app folder name> [<app> ...]
    python3 check_app.py ~/IceStore appflowy

Checks Apps/<app>/ (compose, README, images) and, for apps whose image is
ghcr.io/hsinghhira/<app>, also docker/<app>/ and the build workflow: the full
all-in-one layout, or a wrapper image (upstream image + an IceStore start
script, no aio-init.sh) as Pocket ID uses to make per-install secrets.
A docker/<app>/ that holds only a VERSION file is a tracked third-party app:
no build, the daily bumper moves its compose image: tags (check_tracked).
Prints ERROR / WARN lines and "<app>: N error(s), M warning(s)" per app.
Exit code 1 when any app has an ERROR. Several apps in one run share the
port scan of Apps/, which is most of the run time.
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("pyyaml is missing: pip install pyyaml --break-system-packages")

REPO = "HSinghHira/IceStore"
CDN = f"https://cdn.jsdelivr.net/gh/{REPO}@main/Apps/"
CATEGORIES = {"Media", "Productivity", "Home", "Networking", "AI", "Finance", "Social", "Developer", "Others"}
SITE_ICONS = {"github", "plus", "plus-circle", "issues", "grid", "copy", "check", "search", "info",
              "external-link", "code", "arrow-left", "arrow-right", "package", "tag", "plug", "monitor",
              "table", "file-code", "server", "mail", "globe"}
SECRET = re.compile(r"(?:pass(?:word)?|secret|token|api[_-]?key|private[_-]?key|encryption[_-]?key)", re.I)
PORT_LOW, PORT_HIGH = 6101, 6199
# Apps with many ports get a block of 30 here instead (Ente: 6600, 6630, 6660).
# Once 61xx filled up (Nov 2026), single apps continue from 6690 to 6899.
BLOCK_LOW, BLOCK_HIGH = 6600, 6899
# 6600-6899 filled up too (Nov 2026); the user opened 7000-7099 next,
# then 7100-7199 straight on (Dec 2026). The user then let new apps run on
# through 7200-7299, 7300-7399 and so on without asking (Dec 2026); 8000+ is
# crowded with common app ports, so ask before going past 7999.
THEN_LOW, THEN_HIGH = 7000, 7999
# 7000-7999 filled up (Dec 2026); the user opened 8100-8999 next (8000-8099
# is left out: 8000/8080/8081 are the ports almost every web app uses).
AFTER_LOW, AFTER_HIGH = 8100, 8999
# Ports Chrome, Edge and Firefox refuse to open (ERR_UNSAFE_PORT), from
# Chromium's kRestrictedPorts list. KyDNS on 6697 hit this in Nov 2026.
BROWSER_BLOCKED = {1719, 1720, 1723, 2049, 3659, 4045, 4190, 5060, 5061, 6000, 6566,
                   6665, 6666, 6667, 6668, 6669, 6679, 6697, 10080}
# Ports a protocol fixes, which clients can't be told to change (DNS servers: KyDNS).
FIXED_PORTS = {"53"}
AIO_FILES = ["Dockerfile", "aio-init.sh", "run-svc.sh", "capture-meta.sh", "supervisord.conf",
             "nginx.conf.tpl", ".gitignore"]
OLD_NAMES = re.compile(r"ZimaAppStore|hiraappstore", re.I)
# Written in an address that the person must change before the app works
# (COMPOSE.md 7): http://[ZIMAOS-IP-ADDRESS]:61xx.
IP_PLACEHOLDER = "[ZIMAOS-IP-ADDRESS]"
IP_MARKS = (IP_PLACEHOLDER, "[SERVER-IP]")
# The placeholders IceDash knows (internal/compose/setup.go): it fills in the
# server's address, the app's origin and passwords, and asks for the rest.
# Any other name gets past its setup popup, so keep to these (COMPOSE.md 7).
KNOWN_CHANGEME = re.compile(r"CHANGE_?ME(?:_(?:LAN_IP|PUBLIC_IP|PASSWORD|ORIGIN|RP_ID|IFACE|OIDC_[A-Z0-9_]+))?")
ANY_CHANGEME = re.compile(r"CHANGE_?ME[A-Z0-9_]*")
ANY_IP_MARK = re.compile(r"\[[A-Z0-9-]*IP[A-Z0-9-]*\]")
# IceDash's first-launch popup reads these steps (internal/apps/apps.go, Steps).
HOW_TO_USE = re.compile(r"(?i)\*\*\s*how to use\??\s*\*\*")
PLACEHOLDER = re.compile(r"(?<![A-Za-z0-9])__[A-Z][A-Z0-9_]*__(?![A-Za-z0-9])")

errors, warns = [], []
# Above an image: line, the daily bumper reads these (update_upstream.py).
AUTO_UPDATE = re.compile(r"#\s*auto-update:\s*(?:hold|keep-major|keep-minor)\s*$", re.I)
IMAGE_LINE = re.compile(r"^\s*image:\s*\S")


COMPOSE_ENV = set()
README_VARS = []


def err(msg):
    errors.append(msg)


def warn(msg):
    warns.append(msg)


def text(v):
    if isinstance(v, dict):
        v = v.get("en_US") or next(iter(v.values()), "")
    return str(v or "")


def env_pairs(env):
    if isinstance(env, dict):
        return {str(k): "" if v is None else str(v) for k, v in env.items()}
    out = {}
    for e in env or []:
        k, _, v = str(e).partition("=")
        out[k] = v
    return out


def published(svc):
    out = []
    for p in svc.get("ports") or []:
        if isinstance(p, dict):
            out.append((str(p.get("published", "")), str(p.get("target", ""))))
        else:
            parts = str(p).split("/")[0].split(":")
            out.append((parts[-2] if len(parts) > 1 else "", parts[-1]))
    return out


def url_port(url):
    m = re.match(r"https?://[^/:]+:(\d+)", url or "")
    return m.group(1) if m else None


_PORTS = None  # [(port, app)] of every app, read once per run


def other_apps_ports(root, slug):
    global _PORTS
    if _PORTS is None:
        loader = getattr(yaml, "CSafeLoader", yaml.SafeLoader)  # libyaml: ~10x faster
        _PORTS = []
        for f in sorted(Path(root, "Apps").glob("*/docker-compose.y*ml")):
            try:
                data = yaml.load(f.read_text(encoding="utf-8-sig"), Loader=loader) or {}
            except yaml.YAMLError:
                continue
            for svc in (data.get("services") or {}).values():
                for pub, _ in published(svc or {}):
                    if pub:
                        _PORTS.append((pub, f.parent.name))
            pm = (data.get("x-casaos") or {}).get("port_map")
            if pm not in (None, ""):  # host-network apps only show their port here (same as ports.py)
                _PORTS.append((str(pm), f.parent.name))
    return {pub: app for pub, app in _PORTS if app != slug}


def check_compose(root, slug, app_dir):
    cf = app_dir / "docker-compose.yml"
    if not cf.exists():
        err(f"Apps/{slug}/docker-compose.yml is missing")
        return None
    raw = cf.read_text(encoding="utf-8-sig")
    try:
        data = yaml.safe_load(raw) or {}
    except yaml.YAMLError as ex:
        err(f"docker-compose.yml is not valid YAML: {ex}")
        return None

    lines = raw.splitlines()
    for n, line in enumerate(lines, 1):
        s = line.strip()
        if AUTO_UPDATE.match(s):
            if n >= len(lines) or not IMAGE_LINE.match(lines[n]):
                err(f"docker-compose.yml line {n}: '{s}' must be on the line right above an image: line")
            elif not tracked(root, slug):
                warn(f"docker-compose.yml line {n}: '{s}' does nothing: only apps with a VERSION-only "
                     f"docker/{slug}/ are bumped from the compose file")
            continue
        if s.startswith("#") and not re.match(r"#\s*(thumbnail|screenshot_link)\b|#\s*-\s*https://", s):
            err(f"docker-compose.yml line {n}: explanatory # comment (put it in an x-casaos field)")
    if PLACEHOLDER.search(raw):
        err(f"docker-compose.yml still has template placeholders: {sorted(set(PLACEHOLDER.findall(raw)))}")
    if OLD_NAMES.search(raw):
        err("docker-compose.yml still mentions ZimaAppStore / hiraappstore; use IceStore")

    if data.get("name") != slug:
        err(f"top-level name is '{data.get('name')}', must be the folder name '{slug}'")
    services = data.get("services") or {}
    meta = data.get("x-casaos") or {}
    if not services:
        err("no services")
        return None
    main = meta.get("main")
    if main not in services:
        err(f"x-casaos.main '{main}' is not a service")
        return None

    want_id = f"com.icestore.{slug}"
    top_id = meta.get("id")
    if not top_id:
        err("x-casaos.id is missing (the build action fails without it)")
    elif top_id != want_id:
        warn(f"x-casaos.id is '{top_id}', new apps use '{want_id}' (keep an old id only if people already installed it)")
    for name, svc in services.items():
        svc = svc or {}
        sid = (svc.get("x-casaos") or {}).get("id")
        if svc.get("ports") and sid != top_id:
            err(f"service '{name}': x-casaos.id '{sid}' does not match top-level id '{top_id}'")
        if svc.get("container_name") != name:
            warn(f"service '{name}': container_name is '{svc.get('container_name')}'")
        if svc.get("restart") != "unless-stopped":
            warn(f"service '{name}': restart should be unless-stopped")
        res = (svc.get("deploy") or {}).get("resources") or {}
        if not (res.get("limits") and res.get("reservations")):
            err(f"service '{name}': deploy.resources limits and reservations are required")
        for v in svc.get("volumes") or []:
            src = v.get("source") if isinstance(v, dict) else str(v).split(":")[0]
            if src and src.startswith("/") and not src.startswith("/DATA/AppData/$AppID"):
                warn(f"service '{name}': volume source '{src}' is outside /DATA/AppData/$AppID")

    if meta.get("category") not in CATEGORIES:
        err(f"category '{meta.get('category')}' is not one of {sorted(CATEGORIES)}")
    for key in ("title", "tagline", "description", "icon", "index", "port_map", "scheme", "architectures", "author"):
        if not meta.get(key):
            err(f"x-casaos.{key} is missing")
    # ZimaOS reads x-casaos as JSON into Go string fields: an unquoted number
    # (developer: 9001, version: 1.2) fails to parse and the installed app shows
    # as stopped with no menu (copyparty 2026-11-24).
    for key in ("id", "main", "author", "developer", "category", "icon", "thumbnail", "index",
                "port_map", "scheme", "version", "update_at", "repo", "support", "docs"):
        if key in meta and meta[key] is not None and not isinstance(meta[key], str):
            err(f"x-casaos.{key} is {meta[key]!r} ({type(meta[key]).__name__}); quote it, ZimaOS only reads text here")
    have = [k for k in ("version", "update_at", "release_notes") if meta.get(k)]
    if have and len(have) != 3:
        err(f"version, update_at and release_notes go together (only {have} present)")

    msvc = services[main] or {}
    ports = published(msvc)
    to_check = [(name, pub) for name, svc in services.items() for pub, _ in published(svc or {})]
    if not ports and msvc.get("network_mode") == "host" and meta.get("port_map"):
        # host networking publishes nothing; the app listens on port_map directly
        pm = str(meta["port_map"])
        ports = [(pm, pm)]
        to_check.append((main, pm))
    if not ports:
        err(f"main service '{main}' publishes no port")
    taken = other_apps_ports(root, slug)
    for name, pub in to_check:
        if not pub.isdigit():
            err(f"service '{name}': published port '{pub}' must be a fixed number")
            continue
        if pub in FIXED_PORTS:
            pass
        elif not (PORT_LOW <= int(pub) <= PORT_HIGH or BLOCK_LOW <= int(pub) <= BLOCK_HIGH
                  or THEN_LOW <= int(pub) <= THEN_HIGH or AFTER_LOW <= int(pub) <= AFTER_HIGH):
            err(f"service '{name}': port {pub} is outside {PORT_LOW}-{PORT_HIGH}, {BLOCK_LOW}-{BLOCK_HIGH}, {THEN_LOW}-{THEN_HIGH} and {AFTER_LOW}-{AFTER_HIGH}")
        if pub.isdigit() and int(pub) in BROWSER_BLOCKED:
            err(f"service '{name}': port {pub} is blocked by Chrome, Edge and Firefox (ERR_UNSAFE_PORT); pick another")
        if pub in taken and pub not in FIXED_PORTS:
            err(f"port {pub} is already used by Apps/{taken[pub]}")
        elif pub in taken:
            # A protocol port (DNS on 53) can only be shared, never moved:
            # such apps can't run side by side, and their tips say so.
            warn(f"port {pub} is also published by Apps/{taken[pub]}; only one of them can run at a time")

    for name, svc in services.items():
        image = str((svc or {}).get("image") or "")
        if not image or image.lower().startswith("ghcr.io/hsinghhira/"):
            continue  # all-in-one images are tagged by their own workflow
        tag = image.rsplit(":", 1)[1] if ":" in image.rsplit("/", 1)[-1] else ""
        if "@sha256:" not in image and tag in ("", "latest"):
            warn(f"service '{name}': image {image} is not pinned to a version tag")
    if str(meta.get("version", "")).lower() == "latest":
        warn("x-casaos.version is 'latest'; use the real upstream version")
    if ports and str(meta.get("port_map")) != ports[0][0]:
        err(f"x-casaos.port_map {meta.get('port_map')} does not match the main published port {ports[0][0]}")

    env = env_pairs(msvc.get("environment"))
    COMPOSE_ENV.update(env)
    if "TZ" in env and env["TZ"] != "$TZ":
        err("TZ must be $TZ")
    for k, v in env.items():
        if url_port(v) and ports and url_port(v) != ports[0][0] and ("localhost" in v or any(m in v for m in IP_MARKS)):
            err(f"{k}={v} uses port {url_port(v)}, but the app is published on {ports[0][0]}")
        if SECRET.search(k) and v and not v.startswith("$"):
            warn(f"{k} has a fixed value in the compose file, so every install gets the same one; make it "
                 f"on first start instead (the app itself, aio-init.sh, or a wrapper image, COMPOSE.md 9)")
    descs, notes = {}, {}
    for name, svc in services.items():
        for e in ((svc or {}).get("x-casaos") or {}).get("envs") or []:
            descs[e.get("container")] = name
            notes[e.get("container")] = text(e.get("description"))
    for k in env:
        if k not in descs:
            warn(f"{k} has no x-casaos.envs description")

    # values ZimaOS fills in ($PUID, $PGID, ...) are not settings people choose
    optional = [k for k, v in env.items()
                if k not in ("TZ", "PUBLIC_URL") and not k.startswith("ADMIN_") and not str(v).startswith("$")]
    if len(optional) > 3:
        warn(f"the compose environment has {len(optional)} optional settings ({', '.join(optional)}); keep it short "
             f"and list optional settings in README.md front matter 'variables:' (COMPOSE.md 8)")
    for k, svc_name in descs.items():
        if svc_name == main and k not in env:
            err(f"{k} is described in x-casaos.envs but missing from environment: (users cannot set it)")

    icon_urls = [meta.get("icon"), (msvc.get("labels") or {}).get("icon")]
    shots = meta.get("screenshot_link") or []
    for u in [x for x in icon_urls + [meta.get("thumbnail")] + list(shots) if x]:
        if not str(u).startswith(CDN + slug + "/"):
            err(f"image URL must start with {CDN}{slug}/ : {u}")
        else:
            f = app_dir / str(u)[len(CDN + slug + "/"):]
            if not f.exists():
                err(f"image URL points at a file that is not in the repo: {f.relative_to(root)}")

    tips = text((meta.get("tips") or {}).get("before_install"))
    for k, v in env.items():
        mark = next((m for m in IP_MARKS if m in str(v)), None)
        if not mark:
            continue
        if mark not in tips:
            err(f"{k} starts as {v}, but tips.before_install never tells people to replace {mark}")
        if mark not in notes.get(k, ""):
            warn(f"{k}'s x-casaos.envs description should say to replace {mark} with the ZimaOS IP")

    # every service's values, since IceDash's setup popup shows them all
    for name, svc in services.items():
        for k, v in env_pairs((svc or {}).get("environment")).items():
            odd = [m for m in ANY_CHANGEME.findall(v) if not KNOWN_CHANGEME.fullmatch(m)]
            odd += [m for m in ANY_IP_MARK.findall(v) if m not in IP_MARKS]
            if odd:
                err(f"service '{name}': {k}={v} uses {', '.join(sorted(set(odd)))}, which IceDash can't fill in "
                    f"or ask for; use {IP_PLACEHOLDER}, CHANGEME or a CHANGEME_* name from COMPOSE.md 7")
            if "[SERVER-IP]" in v:
                warn(f"service '{name}': {k} uses [SERVER-IP]; new apps use {IP_PLACEHOLDER} (COMPOSE.md 7). "
                     f"IceDash fills in both, but the image's start script may look for the old one")

    desc = text(meta.get("description"))
    m = HOW_TO_USE.search(desc)
    if not m or not re.search(r"(?m)^\s*1\.\s+\S", desc[m.end():]):
        warn("x-casaos.description has no '**How to use?**' list of numbered steps, "
             "so IceDash's first-launch popup will show none")
    for n in range(2, 40):
        if re.search(rf"(?<!\n){n}\. ", tips) and not re.search(rf"\n\s*{n}\. ", tips):
            err(f"tips.before_install step {n} runs into the previous one (leave a blank line between steps)")
            break
    return data


def check_readme(slug, app_dir):
    rd = app_dir / "README.md"
    if not rd.exists():
        warn(f"Apps/{slug}/README.md is missing; the site falls back to the x-casaos description")
        return
    raw = rd.read_text(encoding="utf-8-sig").replace("\r\n", "\n")
    if PLACEHOLDER.search(raw):
        err(f"README.md still has template placeholders: {sorted(set(PLACEHOLDER.findall(raw)))}")
    m = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", raw, re.S)
    if m:
        try:
            fm = yaml.safe_load(m.group(1)) or {}
        except yaml.YAMLError as ex:
            err(f"README.md front matter is not valid YAML: {ex}")
            return
        unknown = set(fm) - {"name", "tagline", "category", "site", "demo", "source", "services", "screenshots", "variables", "featured", "keywords"}
        if unknown:
            warn(f"README.md front matter keys the site ignores: {sorted(unknown)}")
        if "featured" in fm and not isinstance(fm["featured"], bool):
            err("README.md front matter featured must be true or false")
        kw = fm.get("keywords")
        if kw is None:
            warn("README.md front matter has no keywords; add 5-12 search words (features, categories and the "
                 "products it replaces, e.g. [notes, whiteboard, Notion]) so the site search finds it")
        elif not isinstance(kw, list) or not all(isinstance(k, str) and k.strip() for k in kw):
            err("README.md front matter keywords must be a list of words, e.g. [notes, wiki, Notion]")
        elif len(kw) > 15:
            warn(f"README.md front matter has {len(kw)} keywords; keep it to about 12 of the best")
        for s in fm.get("services") or []:
            ic = s.get("icon", "globe") if isinstance(s, dict) else (s[2] if len(s) > 2 else "globe")
            path = s.get("path", "/") if isinstance(s, dict) else (s[1] if len(s) > 1 else "/")
            if ic not in SITE_ICONS:
                err(f"README.md service icon '{ic}' is not in site/build.py ICONS: {sorted(SITE_ICONS)}")
            if not str(path).startswith("/"):
                warn(f"README.md service path '{path}' should start with /")
        seen = set()
        for i, v in enumerate(fm.get("variables") or []):
            if not isinstance(v, dict) or not v.get("name"):
                err(f"README.md variables item {i + 1} has no name")
                continue
            n = str(v["name"])
            if n in seen:
                err(f"README.md variable {n} is listed twice")
            seen.add(n)
            if n in COMPOSE_ENV:
                err(f"README.md variable {n} is also in the compose environment; keep it in one place")
            if "default" not in v:
                err(f"README.md variable {n} has no default (use \"\" when there is none)")
            elif v["default"] is not None and len(str(v["default"]).split()) > 3 and str(v["default"])[:1].islower():
                warn(f"README.md variable {n} default looks like prose ({v['default']!r}); use the real value or \"\" "
                     f"and explain in the description")
            if not text(v.get("description")):
                err(f"README.md variable {n} has no description")
            if not v.get("group"):
                warn(f"README.md variable {n} has no group")
            README_VARS.append(n)
        caps = fm.get("screenshots") or []
        shots = [p for p in app_dir.glob("screenshot*") if p.suffix.lower() in {".png", ".webp", ".jpg", ".jpeg", ".gif", ".svg"}]
        if caps and len(caps) != len(shots):
            warn(f"README.md has {len(caps)} screenshot captions for {len(shots)} screenshot files")
    if not re.search(r"(?m)^#\s+\S", raw):
        warn("README.md has no '# Title' line (the site drops the first one, so keep it)")
    if not list(app_dir.glob("icon.*")):
        err(f"Apps/{slug}/icon.png is missing")
    if not list(app_dir.glob("screenshot*")):
        warn(f"Apps/{slug} has no screenshot-N.png files; the site hides the slider")


def find_bash():
    """A real bash. On Windows, a bare "bash" starts the WSL launcher in System32, which fails
    with no message when no Linux distro is installed, so use Git Bash or skip the check."""
    found = shutil.which("bash")
    if found and "system32" in found.lower():
        found = None
    if not found and sys.platform == "win32":
        for p in (r"C:\Program Files\Git\bin\bash.exe", r"C:\Program Files\Git\usr\bin\bash.exe"):
            if Path(p).exists():
                found = p
                break
    return found


BASH = find_bash()


def sh_ok(path):
    if not BASH:
        warn(f"{path.name}: shell syntax not checked (no bash found; on Windows install Git for Windows)")
        return
    r = subprocess.run([BASH, "-n", str(path)], capture_output=True, text=True)
    if r.returncode:
        err(f"{path.name} has a shell syntax error: {r.stderr.strip()}")


def check_workflow(root, slug, data, aio, shared=False):
    wf = Path(root, ".github", "workflows", f"build-{slug}.yml")
    if not wf.exists():
        err(f".github/workflows/build-{slug}.yml is missing (nothing builds the image)")
        return
    w = wf.read_text(encoding="utf-8")
    if "workflow_dispatch" not in w:
        err(f"build-{slug}.yml needs 'workflow_dispatch:' (update-upstream.yml starts the build with it)")
    if re.search(r'(?m)^\s*AIO_VERSION:', w):
        err(f'build-{slug}.yml sets AIO_VERSION; move it to docker/{slug}/VERSION '
            '(the bumper may not push workflow files, so it would never move)')
    vf = Path(root, "docker", slug, "VERSION")
    if not vf.exists() or not re.fullmatch(r"\s*\d+\.\d+\.\d+\s*", vf.read_text(encoding="utf-8")):
        err(f'docker/{slug}/VERSION must hold the image version as x.y.z (e.g. 1.0.0)')
    compose_path = Path(root, "Apps", slug, "docker-compose.yml")
    pin = re.search(rf"image:\s*ghcr\.io/hsinghhira/{re.escape(slug)}:(\d+\.\d+\.\d+)(?![\w.-])",
                    compose_path.read_text(encoding="utf-8")) if compose_path.exists() else None
    if pin:
        # move_pin.sh (run by build-image.yml) commits the pin after the push.
        if not re.search(r"(?m)^\s*contents:\s*write", w) or not re.search(r"(?m)^\s*actions:\s*write", w):
            err(f"build-{slug}.yml needs `contents: write` and `actions: write`: the compose file pins "
                f"the image to {pin.group(1)}, and the build moves that pin after it pushes")
        if vf.exists() and vf.read_text(encoding="utf-8").strip() != pin.group(1):
            warn(f"the compose pin ({pin.group(1)}) is not docker/{slug}/VERSION; the next successful "
                 "build moves it, so leave it be rather than raising it by hand")
    if f'"docker/{slug}/**"' not in w:
        err(f'build-{slug}.yml must build on changes to "docker/{slug}/**"')
    if shared and '"docker/_common/**"' not in w:
        err(f'build-{slug}.yml must also build on changes to "docker/_common/**" (the Dockerfile copies from it)')
    arm = "arm64" in (data.get("x-casaos") or {}).get("architectures", [])

    if "uses: ./.github/workflows/build-image.yml" in w:
        # The shared build (build-image.yml) does the test, capture-meta and tags.
        if not re.search(rf"(?m)^\s*app:\s*{re.escape(slug)}\s*$", w):
            err(f"build-{slug}.yml must pass 'app: {slug}' to build-image.yml")
        wrapper = re.search(r"(?m)^\s*kind:\s*wrapper\s*$", w)
        if aio and wrapper:
            err(f"build-{slug}.yml says kind: wrapper, but docker/{slug} is an all-in-one app")
        if not aio and not wrapper:
            err(f"build-{slug}.yml must pass 'kind: wrapper' (docker/{slug} has no aio-init.sh)")
        m = re.search(r"(?m)^\s*platforms:\s*(\S+)", w)
        if arm and m and "linux/arm64" not in m.group(1):
            err("x-casaos lists arm64 but the workflow does not build linux/arm64")
        return

    warn(f"build-{slug}.yml does not use the shared build-image.yml (see templates/build-workflow.yml)")
    if not re.search(rf"/{slug}\b", w):
        err(f"build-{slug}.yml does not push ghcr.io/<owner>/{slug}")
    if aio and "capture-meta.sh" not in w:
        err(f"build-{slug}.yml must run capture-meta.sh before the build")
    if shared:
        if "build-contexts: common=docker/_common" not in w:
            err(f"build-{slug}.yml needs 'build-contexts: common=docker/_common' (the Dockerfile copies from it)")
        if aio and f"dry_run.sh {slug}" not in w:
            err(f"build-{slug}.yml must run 'bash .github/scripts/dry_run.sh {slug}' before the build")
    if arm and "linux/arm64" not in w:
        err("x-casaos lists arm64 but the workflow does not build linux/arm64")


def check_bumper_shapes(root, slug, data, tags):
    """The daily bumper (.github/scripts/update_upstream.py) edits these in place."""
    for tag in tags:
        if tag != "latest" and not re.search(r"\d", tag):
            warn(f"upstream tag '{tag}' has no numbers, so the daily bumper never updates it")
    version = str((data.get("x-casaos") or {}).get("version") or "")
    commit_short = len(version) >= 7 and any(
        re.fullmatch(r"[0-9a-f]{40}", t) and t.startswith(version) for t in tags)
    if tags and version not in tags and not commit_short:
        warn(f"x-casaos.version '{version}' is not the tag of any upstream FROM line, "
             f"so the daily bumper cannot keep it in step (use the main image's tag exactly)")
    compose_text = Path(root, "Apps", slug, "docker-compose.yml").read_text(encoding="utf-8")
    if not re.search(r"(?m)^  release_notes:\n    en_US: \|-?\n", compose_text):
        warn("release_notes is not written as 'en_US: |-' with bullets, so the daily bumper cannot add notes")


def tracked(root, slug):
    """docker/<app>/ holds only VERSION: a third-party app the daily bumper keeps current."""
    d = Path(root, "docker", slug)
    return d.is_dir() and (d / "VERSION").is_file() and not (d / "Dockerfile").exists()


def image_tags(data):
    """[(service, image, tag)] for every service image with a tag (no digest pins)."""
    out = []
    for name, svc in (data.get("services") or {}).items():
        image = str((svc or {}).get("image") or "")
        last = image.rsplit("/", 1)[-1]
        if "@" in image or ":" not in last:
            continue
        out.append((name, image.rsplit(":", 1)[0], image.rsplit(":", 1)[1]))
    return out


def check_tracked(root, slug, data):
    """VERSION-only docker/<app>/: VERSION is the main image's upstream tag (any shape:
    6.3.1, v1.2.3, 20.0-20261015), not an IceStore x.y.z. There is no build workflow."""
    d = Path(root, "docker", slug)
    extra = sorted(f.name for f in d.iterdir() if f.name != "VERSION")
    if extra:
        err(f"docker/{slug}/ has VERSION and no Dockerfile, so it must hold only VERSION "
            f"(a tracked third-party app); also found {extra}")
    version = (d / "VERSION").read_text(encoding="utf-8").strip()
    if not version or re.search(r"\s", version):
        err(f"docker/{slug}/VERSION must be one line: the main image's upstream tag")
        return
    meta = data.get("x-casaos") or {}
    main_svc = (data.get("services") or {}).get(meta.get("main")) or {}
    if str(main_svc.get("image", "")).lower().startswith("ghcr.io/hsinghhira/"):
        err(f"docker/{slug}/ holds only VERSION, but the main image is IceStore's own "
            f"({main_svc.get('image')}); tracked apps run an upstream image")
    if Path(root, ".github", "workflows", f"build-{slug}.yml").exists():
        err(f"build-{slug}.yml exists, but docker/{slug}/ has no Dockerfile to build")
    tags = image_tags(data)
    main_tag = next((t for svc, _, t in tags if svc == meta.get("main")), None)
    if main_tag != version:
        err(f"docker/{slug}/VERSION is '{version}', but the x-casaos main: service "
            f"({meta.get('main')}) has image {main_svc.get('image')}; VERSION must be that image's tag, "
            f"or the daily bumper skips the app")
    elif version in ("latest", "main", "master", "stable", "nightly", "edge", "dev") or not re.search(r"\d", version):
        err(f"docker/{slug}/VERSION is the moving tag '{version}'; track a pinned version tag")
    x_version = str(meta.get("version") or "")
    short = len(x_version) >= 7 and version.startswith(x_version) and re.fullmatch(r"[0-9a-f]{40}", version)
    if x_version != version and not short:
        warn(f"x-casaos.version '{x_version}' is not docker/{slug}/VERSION '{version}'; the bumper "
             f"sets version: only when it equals the main image's tag")
    check_bumper_shapes(root, slug, data, [t for _, _, t in tags])


CRED_PLACEHOLDER = re.compile(
    r"""(?m)^\s*(?:.*\s)?cred_add\s+(?:"[^"]*"|'[^']*'|\S+)\s+"""
    r"""(?:"(?:[^"]*\s)?\((?!\()|'(?:[^']*\s)?\()""")


def check_cred_values(where, body):
    """A cred_add value is the real login, never a hint like '(the one you set in X)'."""
    for m in CRED_PLACEHOLDER.finditer(body):
        line = body[m.start():body.find("\n", m.start())].strip()
        err(f"{where}: cred_add shows a hint in brackets, not the real value: {line}. "
            "Show the value itself (also when the user set it) and put hints in cred_note")


def check_wrapper(root, slug, data):
    """Upstream image + an IceStore start script (per-install secrets), no aio-init.sh."""
    d = Path(root, "docker", slug)
    dockerfile = (d / "Dockerfile").read_text(encoding="utf-8")
    for f in d.iterdir():
        if not f.is_file():
            continue
        body = f.read_text(encoding="utf-8", errors="ignore")
        if PLACEHOLDER.search(body):
            err(f"docker/{slug}/{f.name} still has template placeholders: {sorted(set(PLACEHOLDER.findall(body)))}")
        if OLD_NAMES.search(body):
            err(f"docker/{slug}/{f.name} still mentions ZimaAppStore; use IceStore")
        if (f.suffix == ".sh" or f.name == "Dockerfile") and "\r\n" in body:
            err(f"docker/{slug}/{f.name} has Windows (CRLF) line endings; it must be LF to run in the image")
        if f.suffix == ".sh":
            sh_ok(f)
            check_cred_values(f"docker/{slug}/{f.name}", body)
    # One FROM is the upstream app image. A wrapper may also carry other
    # upstream images it runs beside the app (Paperless-ngx Full: Gotenberg and
    # Tika), each as `FROM <image>:<tag> AS img-<name>` so the daily bumper
    # moves them, plus stages built on those (`FROM img-<name> AS ...`).
    all_froms = re.findall(r"(?m)^FROM\s+(?:--platform=\S+\s+)?(\S+)(?:\s+AS\s+(\S+))?\s*$", dockerfile)
    froms = [img for img, alias in all_froms if not img.startswith("img-")]
    stray = [img for img, alias in all_froms
             if not img.startswith("img-") and alias and not alias.startswith("img-")]
    main = [img for img, alias in all_froms if not alias]
    if len(main) != 1 or stray:
        err(f"a wrapper Dockerfile has exactly one FROM (the upstream image), plus only "
            f"'FROM <image>:<tag> AS img-<name>' side images; found {len(all_froms)}")
    tags = []
    for image in froms:
        tag = image.rsplit(":", 1)[1] if ":" in image.split("/")[-1] else ""
        if not tag or tag == "latest":
            warn(f"FROM {image} is not pinned to a version tag")
        else:
            tags.append(tag)
    m = re.search(r'org\.opencontainers\.image\.source="([^"]+)"', dockerfile)
    if not m or m.group(1).rstrip("/") != f"https://github.com/{REPO}":
        err(f"Dockerfile LABEL org.opencontainers.image.source must be https://github.com/{REPO} (GHCR links the package with it)")
    if not re.search(r"(?m)^ENTRYPOINT\b", dockerfile):
        err("a wrapper Dockerfile must set ENTRYPOINT to its start script")
    check_workflow(root, slug, data, aio=False, shared="COPY --from=common" in dockerfile)
    check_bumper_shapes(root, slug, data, tags)


def check_common(d, slug, dockerfile, init, sup):
    """Rules for apps built on docker/_common (AIO.md 'Shared folder')."""
    if not re.search(r"COPY --from=common .*lib\.sh.*credentials\.sh.* /usr/local/lib/icestore/", dockerfile):
        err("Dockerfile must COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/")
    if "/usr/local/lib/icestore/lib.sh" not in init:
        err("aio-init.sh must source /usr/local/lib/icestore/lib.sh")
    for fn in ("log", "ensure_secret", "ensure_b64", "secret", "as_pg", "prep_chroots", "cred_add"):
        if re.search(rf"(?m)^\s*{fn}\s*\(\)", init):
            err(f"aio-init.sh defines its own {fn}(); use the one in docker/_common/lib.sh")
    # The trial run stops before the database step, so check it here.
    if re.search(r"\bpg_(is_new|initdb|start_local|stop_local|psql)\b", init):
        first_use = re.search(r"\bpg_(is_new|initdb|start_local|stop_local|psql)\b", init).start()
        setup = re.search(r"(?m)^\s*pg_setup /usr/lib/postgresql/\d+/bin", init)
        if not setup or setup.start() > first_use:
            err("aio-init.sh uses the pg_* helpers without 'pg_setup /usr/lib/postgresql/<ver>/bin' before them")
    if "$pgbin" in init and not re.search(r"(?m)^\s*pgbin=", init):
        err("aio-init.sh uses $pgbin but never sets it (use $PGBIN from pg_setup)")
    if re.search(r"(?ms)^chroot_extra\(\) \{\n.*?^\}", init) and \
            not re.search(r"(?ms)^chroot_extra\(\) \{\n.*?\n  return 0\n\}", init):
        err("chroot_extra must end with 'return 0' (a false test as its last line stops aio-init.sh)")
    if "prep_chroots" not in init and "/opt/rootfs/" in dockerfile:
        warn("the Dockerfile has chroot services but aio-init.sh never calls prep_chroots")
    if not re.search(r"(?m)^\s*cred_reset", init):
        err("aio-init.sh must call cred_reset before cred_add (or the banner keeps old lines)")
    if not re.search(r"(?m)^\s*cred_add", init):
        err("aio-init.sh never calls cred_add, so the CREDENTIALS banner is empty")
    check_cred_values(f"docker/{slug}/aio-init.sh", init)
    if re.search(r"(?i)log .*password is \$", init):
        warn("aio-init.sh still logs a password; the CREDENTIALS banner shows it now")
    m = re.search(r"(?ms)^\[program:credentials\]\n(.*?)(?=^\[|\Z)", sup)
    if not m:
        err("supervisord.conf has no [program:credentials] (the CREDENTIALS banner)")
    else:
        body = m.group(1)
        for need in ("command=/usr/local/lib/icestore/credentials.sh", "priority=99",
                     "autorestart=false", "startsecs=0", "stdout_logfile=/dev/stdout"):
            if need not in body:
                err(f"[program:credentials] needs {need}")


def check_aio(root, slug, data):
    d = Path(root, "docker", slug)
    if not d.is_dir():
        err(f"image is ghcr.io/hsinghhira/{slug} but docker/{slug}/ does not exist")
        return
    if (d / "Dockerfile").exists() and not (d / "aio-init.sh").exists():
        check_wrapper(root, slug, data)
        return
    # Apps on docker/_common (Dockerfile has COPY --from=common) use the shared
    # capture-meta.sh, lib.sh and CREDENTIALS banner instead of their own copies.
    shared = "COPY --from=common" in ((d / "Dockerfile").read_text(encoding="utf-8")
                                      if (d / "Dockerfile").exists() else "")
    for f in AIO_FILES:
        if shared and f == "capture-meta.sh":
            if (d / f).exists():
                err(f"docker/{slug}/capture-meta.sh is not used; the workflow runs docker/_common/capture-meta.sh")
            continue
        if not (d / f).exists():
            err(f"docker/{slug}/{f} is missing")
    if (d / "gitignore").exists():
        err(f"docker/{slug}/gitignore must be named .gitignore (with the dot) or git ignores it")
    if any(not (d / f).exists() for f in AIO_FILES[:6] if not (shared and f == "capture-meta.sh")):
        return
    for f in d.iterdir():
        if not f.is_file():
            continue
        body = f.read_text(encoding="utf-8", errors="ignore")
        if PLACEHOLDER.search(body):
            err(f"docker/{slug}/{f.name} still has template placeholders: {sorted(set(PLACEHOLDER.findall(body)))}")
        if OLD_NAMES.search(body):
            err(f"docker/{slug}/{f.name} still mentions ZimaAppStore; use IceStore")
        if f.name in ("aio-init.sh", "run-svc.sh", "capture-meta.sh", "Dockerfile", "supervisord.conf",
                      "nginx.conf.tpl") and "\r\n" in body:
            err(f"docker/{slug}/{f.name} has Windows (CRLF) line endings; it must be LF to run in the image")
    for f in ("aio-init.sh", "run-svc.sh", "capture-meta.sh"):
        if (d / f).exists():
            sh_ok(d / f)

    dockerfile = (d / "Dockerfile").read_text(encoding="utf-8")
    init = (d / "aio-init.sh").read_text(encoding="utf-8")
    runsvc = (d / "run-svc.sh").read_text(encoding="utf-8")
    sup = (d / "supervisord.conf").read_text(encoding="utf-8")
    tpl = (d / "nginx.conf.tpl").read_text(encoding="utf-8")

    strict = re.findall(r"(?m)^FROM [^ ]+ AS img-([a-z0-9]+)$", dockerfile)
    loose = re.findall(r"(?m)^FROM .* AS img-", dockerfile)
    if len(strict) != len(loose):
        err("a 'FROM ... AS img-<name>' line is not in the exact form capture-meta.sh reads")
    for name in strict:
        if re.search(rf"(?m)^FROM [^ ]+:latest AS img-{name}$", dockerfile) or \
                re.search(rf"(?m)^FROM [^ :]+ AS img-{name}$", dockerfile):
            warn(f"img-{name} is not pinned to a version tag")
    m = re.search(r'org\.opencontainers\.image\.source="([^"]+)"', dockerfile)
    if not m or m.group(1).rstrip("/") != f"https://github.com/{REPO}":
        err(f"Dockerfile LABEL org.opencontainers.image.source must be https://github.com/{REPO} (GHCR links the package with it)")
    if "EXPOSE 8080" not in dockerfile:
        err("Dockerfile must EXPOSE 8080 (the gateway port)")
    if not re.search(r"(?m)^GATEWAY_PORT=8080$", init):
        err("aio-init.sh must set GATEWAY_PORT=8080")

    programs = re.findall(r"(?m)^\[program:([\w-]+)\]", sup)
    if "gateway" not in programs:
        err("supervisord.conf has no [program:gateway]")
    case_labels = set(re.findall(r"(?m)^\s+([\w-]+)\)", runsvc))
    if shared:
        check_common(d, slug, dockerfile, init, sup)
    else:
        warn("not on docker/_common yet (shared helpers and the CREDENTIALS banner); see AIO.md 'Shared folder'")
    for p in programs:
        if p == "credentials" and shared:
            continue
        if p not in strict and p not in case_labels:
            err(f"[program:{p}] is neither an img-{p} stage nor a built-in case in run-svc.sh")
    for name in strict:
        if name not in programs and re.search(rf"COPY --from=img-{name}\s+/\s+/opt/rootfs/{name}/", dockerfile):
            err(f"img-{name} is copied into /opt/rootfs but has no [program:{name}]")
        if name in programs and not re.search(rf"(?m)^write_env {name}\b", init):
            err(f"service '{name}' has no 'write_env {name}' in aio-init.sh (run-svc.sh needs /run/aio/{name}.env)")
        chroot = re.search(rf"COPY --from=img-{name}\s+/\s+/opt/rootfs/{name}/", dockerfile)
        is_native = re.search(rf'NATIVE="[^"]*\b{name}\b|\b{name}\b[\w|]*\)\s*native=1', runsvc)
        if name in programs and not chroot and not is_native and name not in case_labels:
            warn(f"img-{name}: not copied to /opt/rootfs/{name}/ and not listed as native in run-svc.sh")

    for token in ("@GATEWAY_PORT@", "@EXTRA_LISTEN@"):
        if token not in tpl:
            err(f"nginx.conf.tpl is missing {token}")
    for token in set(re.findall(r"@[A-Z_]+@", tpl)):
        if f"s/{token}/" not in init:
            err(f"nginx.conf.tpl uses {token} but aio-init.sh never replaces it")

    services = data.get("services") or {}
    main = services[(data.get("x-casaos") or {}).get("main")] or {}
    ports = published(main)

    # Settings: every compose variable must reach a service, and blanks must be skipped.
    for line in re.findall(r"(?m)^[^#\n]*env\s*\|\s*grep[^\n]*>>[^\n]*$", init):
        if not re.search(r"=\.|=\S\)|\$2", line):
            err("aio-init.sh forwards variables with a bare 'env | grep ... >>', which also forwards blank "
                "values and overrides the defaults; use pass_env (AIO.md 3.5)")
    patterns = re.findall(r"(?m)^\s*pass_env\s+[\w-]+\s+'([^']+)'", init)
    for k in list(env_pairs(main.get("environment"))) + README_VARS:
        if re.search(rf"\${{?{re.escape(k)}\b", init) or re.search(rf"(?m)^\s*set_json\s+{re.escape(k)}\b", init):
            continue
        if any(re.fullmatch(f"(?:{p})", k) for p in patterns):
            continue
        err(f"{k} is a setting (compose environment or README variables) but aio-init.sh never reads it "
            f"(setting it would do nothing); "
            f"use it in write_env, set_json or a pass_env pattern")
    if ports and ports[0][1] != "8080":
        err(f"all-in-one apps publish container port 8080 (found target {ports[0][1]})")
    if "/opt/rootfs/" in dockerfile and main.get("privileged") is not True:
        err("chroot services need privileged: true (aio-init.sh mounts /proc for them)")
    if any(IP_PLACEHOLDER in str(v) for v in env_pairs(main.get("environment")).values()) \
            and IP_PLACEHOLDER not in init:
        err(f"the compose file ships {IP_PLACEHOLDER} in an address, but aio-init.sh never handles it "
            f"(it would reach the app as is); see AIO.md 3.5")
    m = re.search(r"PUBLIC_URL:-(\S+?)\}", init)
    if m and ports and url_port(m.group(1)) != ports[0][0]:
        err(f"aio-init.sh default PUBLIC_URL {m.group(1)} does not use the published port {ports[0][0]}")

    hc = " ".join(map(str, (main.get("healthcheck") or {}).get("test") or []))
    m1 = re.search(r"127\.0\.0\.1:8080(\S*)", hc)
    m2 = re.search(r"127\.0\.0\.1:8080(\S*)", dockerfile)
    if not m1:
        warn("compose healthcheck does not call http://127.0.0.1:8080/...")
    elif m2 and m1.group(1).strip('"') != m2.group(1).strip('"'):
        err(f"compose healthcheck path {m1.group(1)} differs from the Dockerfile HEALTHCHECK {m2.group(1)}")

    check_workflow(root, slug, data, aio=True, shared=shared)
    tags = re.findall(r"(?m)^FROM [^ :]+:(\S+) AS img-[a-z0-9]+$", dockerfile)
    check_bumper_shapes(root, slug, data, tags)


def check_one(root, slug):
    """Check one app; returns its number of errors."""
    errors.clear()
    warns.clear()
    COMPOSE_ENV.clear()
    README_VARS.clear()
    app_dir = root / "Apps" / slug
    if not app_dir.is_dir():
        err(f"{app_dir} does not exist")
    else:
        if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", slug):
            err(f"folder name '{slug}' must be lowercase letters, digits and dashes")

        data = check_compose(root, slug, app_dir)
        check_readme(slug, app_dir)
        if data:
            main_svc = (data.get("services") or {}).get((data.get("x-casaos") or {}).get("main")) or {}
            # An image built in another HSinghHira repo (x-casaos.repo points there,
            # e.g. HSinghHira/IceTools) has no docker/<app>/ here: check it as a
            # simple app.
            repo = str((data.get("x-casaos") or {}).get("repo") or "")
            built_elsewhere = (re.match(r"https://github\.com/HSinghHira/(?!IceStore(?:[/\"]|$))[\w.-]+/?$", repo, re.I)
                               and not Path(root, "docker", slug).exists())
            if tracked(root, slug):
                check_tracked(root, slug, data)
            elif built_elsewhere:
                if not re.search(r":\d+\.\d+\.\d+$", str(main_svc.get("image", ""))):
                    warn(f"image {main_svc.get('image')} is built in {repo}; pin it to a version tag (x.y.z)")
            elif str(main_svc.get("image", "")).lower().startswith(f"ghcr.io/hsinghhira/{slug}"):
                check_aio(root, slug, data)
            elif str(main_svc.get("image", "")).lower().startswith("ghcr.io/hsinghhira/"):
                err(f"image {main_svc.get('image')} should be named ghcr.io/hsinghhira/{slug}")

    for w in warns:
        print(f"WARN  {w}")
    for e in errors:
        print(f"ERROR {e}")
    print(f"\n{slug}: {len(errors)} error(s), {len(warns)} warning(s)", flush=True)
    return len(errors)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    root = Path(sys.argv[1]).resolve()
    failed = 0
    for slug in sys.argv[2:]:
        failed += check_one(root, slug) > 0
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
