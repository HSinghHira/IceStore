#!/usr/bin/env python3
"""Build the IceStore website from the Apps/ folder.

    pip install -r site/requirements.txt
    python site/build.py            # writes ./_site
    python -m http.server -d _site  # preview at http://localhost:8000

    python site/build.py --out dist --no-clean   # add the site to an existing store bundle

Every folder in Apps/ becomes a page at app/<folder>/. What is read from it:

  docker-compose.yml  name, tagline, image, ports, variables, category (x-casaos block)
  README.md           the Introduction tab; optional front matter (see below)
  icon.*              the app icon
  screenshot-*.*      the screenshot slider, in number order

README front matter (all optional):

  name, tagline, category    override the values from x-casaos
  site, source               "Visit project site" and "View source" links
  services                   list of [name, path, icon] or {name, path, icon, port}, shown
                             under App details; port picks another published port (default: the first)
  screenshots                captions for the screenshots, in order, e.g. [home, editor]
  featured                   true: shown in the Featured row (website and IceDash's IceStore)
  keywords                   words people search for that the name and tagline miss: features,
                             categories and the products it replaces, e.g. [notes, whiteboard, Notion].
                             The site search matches them (after the name, before the tagline)

Site files:

  site.json                  site name, tagline, home page title/description, links; custom_bundles
                             turns on custom bundle links (custom/, Saved apps; see cloudflare/README.md)
  templates/shell.html       the page: header, footer, search, cookie notice. Every address below is
                             this one page, opened at its own view, with its own title, description
                             and structured data in <head>
  static/js/ice.js           the app that draws every view (home, apps, app pages, bundles, What's new,
                             saved apps, roadmap, badges, questions, privacy, terms). It reads data/
  static/css/ice.css         its styles
  app-badge/                 the badge picker is a view in ice.js; the badge SVGs come from
                             .github/scripts/app_badges.py, run after this script
  roadmap.json               apps planned for the store, shown on roadmap/ (icons in static/img/roadmap/)
  synonyms.json              groups of words the site search treats as one (note, notes, notebook ...)
  bundles.json               app bundles, listed at bundles/ and each a page at bundles/<id>/: id, name,
                             tagline, desc, keywords (for structured data), and apps (Apps/ folder
                             slugs, in order) and/or match (a slug glob, e.g. "ky*")
  legacy-added.json          {Apps folder: UTC time} when apps moved over from HSinghHira/ZimaAppStore
                             were first added there; older than this repo's history, so it wins
  static/                    copied as-is: css/, js/, favicon/, img/

What the build writes besides the pages:

  data/apps.json             every app (name, tagline, category, icon place, dates, port, memory, stars)
  data/details-<n>.json      the rest of each app (settings, compose file, README), in 16 files
  data/roadmap-0.json, -1.json   the planned apps, first 60 and the rest
  img/icons-<n>.webp         app icons, 120 to a sheet; img/plan-<n>.webp the roadmap icons
  shots/<app>-<n>.webp       screenshots, at most 800 px wide (encoded once, kept in .cache/site-shots)
  app/<app>/                 the app's page, its original icon and screenshots and docker-compose.yml

Every view of the site has its own address, the page written for it here: app/<slug>/, apps/,
bundles/<id>/, roadmap/, app-badge/ ... (the addresses sitemap.xml lists). js/ice.js opens the view
and keeps that address, moving between views with history.pushState, so search engines see no
redirect. Old /#view links still open their view and move to its address. Without JavaScript a page
shows a plain list of its apps and links.
"""
import argparse
import datetime
import fnmatch
import hashlib
import html
import importlib.util
import io
import json
import math
import os
import re
import time
import urllib.request
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
import shutil
import subprocess
import sys
from pathlib import Path
from urllib.parse import urlencode, urlparse

import markdown
import yaml

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
TPL = HERE / "templates"
STATIC = HERE / "static"
IMG_EXT = {".png", ".webp", ".jpg", ".jpeg", ".gif", ".svg"}
SECRET = r"(?:pass(?:word)?|secret|token|api[_-]?key|private[_-]?key|encryption[_-]?key)"
DEFAULTS = {
    "site_name": "IceStore",
    "tagline": "3rd-Party Community AppStore for Zima OS, Casa OS, ReCasa OS, Homeio and MOS",
    "title": "IceStore – Community Apps for ZimaOS, CasaOS, ReCasaOS, Homeio & MOS",
    "description": "Browse self-hosted apps and add the IceStore community app store to ZimaOS, CasaOS, "
                   "ReCasaOS, Homeio or MOS with one link. Free and open source.",
    "repo": "https://github.com/HSinghHira/IceStore",
    "base_url": "https://icestore.app/",
    "author": "Harman Singh Hira",
    "author_url": "https://github.com/HSinghHira",
    "twitter": "",  # an X (Twitter) handle such as "@name", for twitter:site and twitter:creator
}
OSES = [  # id, name, logo (a path under site/static/, served by the site itself)
    ("zimaos", "ZimaOS", "img/os/zimaos.png"),
    ("casaos", "CasaOS", "img/os/casaos.png"),
    ("recasaos", "ReCasaOS", "img/os/recasaos.png"),
    ("homeio", "Homeio", "img/os/homeio.webp"),
    # MOS ships a transparent black mark; this copy sits on white so it shows on the dark theme
    ("mos", "MOS", "img/os/mos.png"),
    # Made from Apps/ by platforms/generate.py into stores/ (see stores/README.md)
    ("portainer", "Portainer", "img/os/portainer.svg"),
    ("cosmos", "Cosmos Cloud", "img/os/cosmos.png"),
    ("dockge", "Dockge", "img/os/dockge.png"),
    ("komodo", "Komodo", "img/os/komodo.svg"),
    ("yacht", "Yacht", "img/os/yacht.svg"),
]


def platform_apps(root):
    """{platform: set of app slugs} for the stores in stores/ (an app can be left out of one)."""
    st = root / "stores"
    found = {}
    try:
        found["portainer"] = {t["name"] for t in json.loads((st / "portainer/templates.json").read_text("utf-8"))["templates"]}
        found["yacht"] = {t["name"] for t in json.loads((st / "yacht/templates.json").read_text("utf-8"))}
        found["cosmos"] = {a["id"] for a in json.loads((st / "cosmos/index.json").read_text("utf-8"))["all"]}
    except (OSError, ValueError, KeyError):
        pass
    if (st / "dockge").is_dir():
        found["dockge"] = {p.name for p in (st / "dockge").iterdir() if (p / "compose.yaml").is_file()}
    if (st / "komodo").is_dir():
        found["komodo"] = {p.stem for p in (st / "komodo").glob("*.toml")}
    return found
# x-casaos category -> schema.org applicationCategory (anything else: UtilitiesApplication)
APP_TYPES = {
    "productivity": "BusinessApplication", "documents": "BusinessApplication", "business": "BusinessApplication",
    "finance": "FinanceApplication", "media": "MultimediaApplication", "music": "MultimediaApplication",
    "video": "MultimediaApplication", "photos": "MultimediaApplication", "gallery": "MultimediaApplication",
    "developer": "DeveloperApplication", "development": "DeveloperApplication",
    "security": "SecurityApplication", "communication": "CommunicationApplication", "chat": "CommunicationApplication",
    "social": "SocialNetworkingApplication", "education": "EducationalApplication", "games": "GameApplication",
    "gaming": "GameApplication", "home automation": "HomeApplication", "smart home": "HomeApplication",
    "network": "UtilitiesApplication", "utilities": "UtilitiesApplication",
}
ICONS = {
    "github": '<path d="M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.4 5.4 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65-.17.6-.22 1.23-.15 1.85v4"/><path d="M9 18c-4.51 2-5-2-7-2"/>',
    "plus": '<path d="M5 12h14M12 5v14"/>',
    "plus-circle": '<circle cx="12" cy="12" r="10"/><path d="M8 12h8M12 8v8"/>',
    "issues": '<circle cx="12" cy="12" r="10"/><circle cx="12" cy="12" r="1"/>',
    "grid": '<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/>',
    "copy": '<rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/>',
    "check": '<path d="M20 6 9 17l-5-5"/>',
    "search": '<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>',
    "info": '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4M12 8h.01"/>',
    "external-link": '<path d="M15 3h6v6M10 14 21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/>',
    "code": '<path d="m16 18 6-6-6-6M8 6l-6 6 6 6"/>',
    "arrow-left": '<path d="M19 12H5M12 19l-7-7 7-7"/>',
    "arrow-right": '<path d="M5 12h14M12 5l7 7-7 7"/>',
    "package": '<path d="M11 21.73a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73zM12 22V12M3.3 7 12 12l8.7-5"/>',
    "tag": '<path d="M12.59 2.59A2 2 0 0 0 11.17 2H4a2 2 0 0 0-2 2v7.17a2 2 0 0 0 .59 1.41l8.7 8.7a2.43 2.43 0 0 0 3.42 0l6.58-6.58a2.43 2.43 0 0 0 0-3.42z"/><circle cx="7.5" cy="7.5" r=".5"/>',
    "plug": '<path d="M12 22v-5M9 8V2M15 8V2M18 8v5a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4V8z"/>',
    "monitor": '<rect x="2" y="3" width="20" height="14" rx="2"/><path d="M8 21h8M12 17v4"/>',
    "table": '<rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 9h18M3 15h18M9 3v18"/>',
    "file-code": '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M10 13l-2 2 2 2M14 13l2 2-2 2"/>',
    "server": '<rect x="2" y="2" width="20" height="8" rx="2"/><rect x="2" y="14" width="20" height="8" rx="2"/><path d="M6 6h.01M6 18h.01"/>',
    "mail": '<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-10 6L2 7"/>',
    "cpu": '<rect x="4" y="4" width="16" height="16" rx="2"/><rect x="9" y="9" width="6" height="6" rx="1"/><path d="M15 2v2M15 20v2M2 15h2M2 9h2M20 15h2M20 9h2M9 2v2M9 20v2"/>',
    "star": '<path d="M11.5 2.3a.6.6 0 0 1 1 0l2.6 5.4 5.9.8a.6.6 0 0 1 .3 1l-4.3 4.2 1 5.9a.6.6 0 0 1-.8.6L12 17.4l-5.3 2.8a.6.6 0 0 1-.8-.6l1-5.9-4.3-4.2a.6.6 0 0 1 .3-1l5.9-.8z"/>',
    "calendar": '<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/>',
    "commit": '<circle cx="12" cy="12" r="3"/><path d="M3 12h6M15 12h6"/>',
    "rss": '<path d="M4 11a9 9 0 0 1 9 9M4 4a16 16 0 0 1 16 16"/><circle cx="5" cy="19" r="1"/>',
    "download": '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3"/>',
    "globe": '<circle cx="12" cy="12" r="10"/><path d="M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20M2 12h20"/>',
    "layers": '<path d="m12 2 10 5-10 5L2 7z"/><path d="m2 17 10 5 10-5M2 12l10 5 10-5"/>',
    "briefcase": '<rect x="2" y="7" width="20" height="14" rx="2"/><path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2M2 13h20"/>',
    "film": '<rect x="2" y="3" width="20" height="18" rx="2"/><path d="M7 3v18M17 3v18M2 8h5M2 16h5M17 8h5M17 16h5M2 12h20"/>',
    "network": '<rect x="9" y="2" width="6" height="6" rx="1"/><rect x="2" y="16" width="6" height="6" rx="1"/><rect x="16" y="16" width="6" height="6" rx="1"/><path d="M5 16v-3a1 1 0 0 1 1-1h12a1 1 0 0 1 1 1v3M12 12V8"/>',
    "home": '<path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z"/>',
    "sparkles": '<path d="M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9zM19 15l.8 2.2L22 18l-2.2.8L19 21l-.8-2.2L16 18l2.2-.8zM5 2l.6 1.4L7 4l-1.4.6L5 6l-.6-1.4L3 4l1.4-.6z"/>',
    "users": '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.9M16 3.1a4 4 0 0 1 0 7.8"/>',
    "wallet": '<path d="M19 7V5a2 2 0 0 0-2-2H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2"/><path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4"/>',
    "shapes": '<path d="M8.3 10a.7.7 0 0 1-.6-1.1l3.7-6a.7.7 0 0 1 1.2 0l3.7 6a.7.7 0 0 1-.6 1.1z"/><rect x="3" y="14" width="7" height="7" rx="1"/><circle cx="17.5" cy="17.5" r="3.5"/>',
}


def warn(msg):
    print(f"::warning::{msg}")  # shows as an annotation in GitHub Actions


# ---------------------------------------------------------------- reading apps

def text(v, keep_lines=False):
    """x-casaos strings are plain text or {en_US: text}."""
    if isinstance(v, dict):
        v = v.get("en_US") or next(iter(v.values()), "")
    v = str(v or "").strip()
    return v if keep_lines else re.sub(r"\s+", " ", v)


def front_matter(raw):
    raw = raw.replace("\r\n", "\n").lstrip("﻿")
    m = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)", raw, re.S)
    if not m:
        return {}, raw
    return (yaml.safe_load(m.group(1)) or {}), raw[m.end():]


def split_image(image):
    name, tag = image, "latest"
    if ":" in image.rsplit("/", 1)[-1]:
        name, tag = image.rsplit(":", 1)
    return name, tag


def env_pairs(env):
    if isinstance(env, dict):
        return [(str(k), "" if v is None else str(v)) for k, v in env.items()]
    return [tuple((str(e).split("=", 1) + [""])[:2]) for e in env or []]


def published_ports(svc):
    out = []
    for p in svc.get("ports") or []:
        if isinstance(p, dict):
            port = p.get("published") or p.get("target")
        else:
            parts = str(p).split("/")[0].split(":")
            port = parts[-2] if len(parts) > 1 else parts[0]
        if port:
            out.append(str(port))
    return out


def redact(key, value):
    """Passwords and keys in compose files are placeholders; never print them on the site."""
    if value and not value.startswith("$") and re.search(SECRET, key, re.I):
        return "change-me"
    return value


def redact_text(src):
    # [ \t]*, not \s*: a blank value must not let the match run on into the next line
    pat = r"(?im)^([ \t]*(?:-[ \t]*)?[\w.-]*" + SECRET + r"[\w.-]*[ \t]*[=:][ \t]*)(?!\$|[ \t]*$)(\S.*)$"
    return re.sub(pat, r"\1change-me", src)


def fix_lists(src):
    """Allow a list to start right after a line of text, as README authors often write it."""
    item, out = re.compile(r"^\s*(?:[-*+]|\d+\.)\s"), []
    for line in src.split("\n"):
        prev = out[-1] if out else ""
        if prev.strip() and item.match(line) and not item.match(prev) and not prev.startswith((" ", "\t")):
            out.append("")
        out.append(line)
    return "\n".join(out)


def render_md(src):
    return markdown.markdown(fix_lists(src), extensions=["fenced_code", "tables", "sane_lists"])


def natural(p):
    return [int(x) if x.isdigit() else x.lower() for x in re.split(r"(\d+)", p.name)]


def git_dates():
    """{folder: (added, updated)} as Unix times, from git history (empty without git).
    added = first commit that touched Apps/<folder>; updated = last commit that changed an
    `image:` line there (a version bump), else added. Needs the full history (fetch-depth: 0)."""
    def log(*args):
        r = subprocess.run(["git", "-C", str(ROOT), "log", "--format=@%ct", "--name-only", *args, "--", "Apps"],
                           capture_output=True, text=True, encoding="utf-8")
        if r.returncode:
            return {}
        seen, t = {}, 0
        for line in r.stdout.splitlines():  # newest first
            if line.startswith("@"):
                t = int(line[1:])
            elif line.count("/") >= 2:
                seen.setdefault(line.split("/")[1], []).append(t)
        return seen

    try:
        touched, bumped = log(), log(r"-G^\s*image:")
    except OSError:
        return {}
    dates = {f: (min(ts), max(bumped.get(f) or [min(ts)])) for f, ts in touched.items()}
    # apps that came over from the old ZimaAppStore repo keep the date they were first added there
    for f, iso in legacy_added().items():
        if f in dates:
            dates[f] = (min(dates[f][0], iso), dates[f][1])
    return dates


def legacy_added():
    """{folder: Unix time} from legacy-added.json (first commit of Apps/<folder> in ZimaAppStore)."""
    p = HERE / "legacy-added.json"
    if not p.exists():
        return {}
    return {f: int(datetime.datetime.strptime(v, "%Y-%m-%dT%H:%M:%SZ")
                   .replace(tzinfo=datetime.timezone.utc).timestamp())
            for f, v in json.loads(p.read_text(encoding="utf-8")).items()}


def roadmap_dates():
    """{url: Unix time} when each roadmap.json entry's url first appeared in a commit (empty without git)."""
    try:
        r = subprocess.run(["git", "-C", str(ROOT), "log", "--reverse", "--format=@%ct", "-p", "--unified=0",
                            "--", "site/roadmap.json"], capture_output=True, text=True, encoding="utf-8")
    except OSError:
        return {}
    if r.returncode:
        return {}
    seen, t = {}, 0
    for line in r.stdout.splitlines():  # oldest first
        if line.startswith("@") and line[1:].isdigit():
            t = int(line[1:])
        elif line.startswith("+") and not line.startswith("+++"):
            for u in re.findall(r'"url":\s*"([^"]+)"', line):
                seen.setdefault(u, t)
    return seen


def day_label(ts):
    """'20 Aug 2026' and its ISO date, for a Unix time."""
    d = datetime.datetime.fromtimestamp(ts, datetime.timezone.utc)
    return f"{d.day} {d:%b %Y}", d.strftime("%Y-%m-%d")


def load_app(folder):
    slug = re.sub(r"[^a-z0-9._-]+", "-", folder.name.lower()).strip("-")
    cf = next((folder / n for n in ("docker-compose.yml", "docker-compose.yaml") if (folder / n).exists()), None)
    if not cf:
        raise ValueError("missing docker-compose.yml")
    raw = cf.read_text(encoding="utf-8-sig").replace("\r\n", "\n")
    data = yaml.safe_load(raw) or {}
    services = data.get("services") or {}
    if not services:
        raise ValueError("no services in docker-compose.yml")
    meta = data.get("x-casaos") or {}
    main_name = meta.get("main") if meta.get("main") in services else next(iter(services))
    main = services[main_name] or {}
    if not main.get("image"):
        raise ValueError(f"service '{main_name}' has no image")

    rd = folder / "README.md"
    fm, body = front_matter(rd.read_text(encoding="utf-8-sig")) if rd.exists() else ({}, "")
    body = re.sub(r"\A\s*#\s+.*\n", "", body, count=1)  # the page already shows the title

    name = str(fm.get("name") or text(meta.get("title")) or folder.name)
    tagline = str(fm.get("tagline") or text(meta.get("tagline")))
    desc_md = text(meta.get("description"), keep_lines=True)
    if body.strip():
        intro, intro_md = render_md(body), fix_lists(body)
    else:
        warn(f"Apps/{folder.name}: no README.md, using the description from x-casaos")
        intro = render_md(desc_md) if desc_md else f"<p>{html.escape(tagline or name)}</p>"
        intro_md = fix_lists(desc_md) if desc_md else (tagline or name)
    tagline = tagline or re.sub(r"\s+", " ", desc_md)[:160]

    image, version = split_image(str(main["image"]))
    ports = published_ports(main)
    if not ports:
        warn(f"Apps/{folder.name}: no ports found")

    # variable descriptions live in the service's own x-casaos block (the top-level one is also checked)
    svc_meta = main.get("x-casaos") or {}
    envs = list(svc_meta.get("envs") or []) + list(meta.get("envs") or [])
    notes = {e.get("container"): text(e.get("description")) for e in envs if isinstance(e, dict)}
    env = [(k, redact(k, v), notes.get(k, "")) for k, v in env_pairs(main.get("environment"))]

    # more settings: README front matter `variables:` (not in the compose file, so
    # people add them in the app settings themselves). Grouped by `group`.
    in_compose = {k for k, _, _ in env}
    more = []
    for i, x in enumerate(fm.get("variables") or []):
        if not isinstance(x, dict) or not x.get("name"):
            warn(f"Apps/{folder.name}: README variables item {i + 1} has no name")
            continue
        k = str(x["name"]).strip()
        if k in in_compose:
            warn(f"Apps/{folder.name}: README variable {k} is also in docker-compose.yml; shown once")
            continue
        dv = x.get("default", "")
        dv = "" if dv is None else (str(dv).lower() if isinstance(dv, bool) else str(dv))
        more.append((str(x.get("group") or "More settings"), k, dv, text(x.get("description"))))  # defaults, not secrets

    path = str(meta.get("index") or "/")
    default_svcs = [["Web UI", path, "globe"]] if ports else []
    svcs = []
    for s in fm.get("services", default_svcs) or []:
        if isinstance(s, dict):
            s = [s.get("name"), s.get("path", "/"), s.get("icon", "globe"), s.get("port")]
        p = str(s[1]) if len(s) > 1 else "/"
        ic = str(s[2]) if len(s) > 2 and s[2] else "globe"
        if ic not in ICONS:
            warn(f"Apps/{folder.name}: unknown service icon '{ic}', using globe")
            ic = "globe"
        port = str(s[3]) if len(s) > 3 and s[3] else (ports[0] if ports else "")
        if ports and port not in ports:
            warn(f"Apps/{folder.name}: service '{s[0]}' port {port} is not published, using {ports[0]}")
            port = ports[0]
        svcs.append((str(s[0]), p if p.startswith("/") else "/" + p, ic, port))

    repo = str(fm.get("source") or meta.get("repo") or "")
    site = str(fm.get("site") or repo)
    icon = next((p for p in sorted(folder.glob("icon.*"), key=natural) if p.suffix.lower() in IMG_EXT), None)
    shots = [p for p in sorted(folder.glob("screenshot*"), key=natural) if p.suffix.lower() in IMG_EXT]
    captions = [str(c) for c in (fm.get("screenshots") or [])]
    if not icon:
        warn(f"Apps/{folder.name}: no icon.png, using a letter tile")
    if not shots:
        warn(f"Apps/{folder.name}: no screenshot-*.png, the slider is hidden")

    return {
        "slug": slug, "folder": folder, "icon": icon, "shots": shots,
        "name": name, "desc": tagline, "image": image, "version": version, "ports": ports,
        "category": str(fm.get("category") or text(meta.get("category"))),
        "arch": [str(x) for x in (meta.get("architectures") or [])],
        # the app's own version and release date from x-casaos (the image tag is often just "latest")
        "app_version": str(meta.get("version") or "").strip(), "update_at": str(meta.get("update_at") or "").strip(),
        "site": site, "src": repo or site, "demo": str(fm.get("demo") or ""), "svcs": svcs, "env": env, "more": more, "captions": captions,
        "compose": redact_text(raw).rstrip(), "intro": intro, "intro_md": intro_md,
        # the id in index.json (com.icestore.<compose name>) and the Featured flag
        "store_id": "com.icestore." + str(data.get("name") or slug), "featured": fm.get("featured") is True,
        "keywords": keywords(folder.name, fm.get("keywords")),
    }


def keywords(slug, v):
    """README front matter keywords: a list (or one comma-separated string) of search words."""
    if v is None:
        warn(f"Apps/{slug}: no keywords in README front matter, search only knows its name and tagline")
        return []
    items = v.split(",") if isinstance(v, str) else v if isinstance(v, list) else []
    if not items:
        warn(f"Apps/{slug}: README keywords should be a list, e.g. [notes, wiki, Notion]")
    out = []
    for x in items:
        x = re.sub(r"\s+", " ", str(x)).strip()
        if x and x.lower() not in (k.lower() for k in out):
            out.append(x)
    return out


def synonyms():
    """site/synonyms.json: [[word, word, ...], ...]; the site search reads every word of a group as the first one."""
    p = HERE / "synonyms.json"
    if not p.exists():
        return []
    groups = [[str(w).strip().lower() for w in g if str(w).strip()] for g in json.loads(p.read_text(encoding="utf-8"))]
    seen = {}
    for g in groups:
        for w in g:
            if " " in w:
                warn(f"synonyms.json: '{w}' has a space; search matches single words, so it is never used")
            if w in seen and seen[w] != g[0]:
                warn(f"synonyms.json: '{w}' is in two groups ({seen[w]}, {g[0]})")
            seen.setdefault(w, g[0])
    return [g for g in groups if len(g) > 1]


# ---------------------------------------------------------------- rendering

def e(s):
    return html.escape(str(s))


def hue(name):
    return sum(ord(c) for c in name) % 40


def wsrv(url, **opts):
    """Resized, recompressed copy of a public image via the wsrv.nl image CDN.
    GIFs (animation) and SVGs (vectors) are left as they are."""
    if url.lower().endswith((".gif", ".svg")):
        return url
    return "https://wsrv.nl/?" + urlencode({"url": url, **opts})


def js(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")


def categories(apps):
    """{category: count}, biggest first, "Others" last."""
    counts = {}
    for a in apps:
        if a["category"]:
            counts[a["category"]] = counts.get(a["category"], 0) + 1
    order = sorted(counts, key=lambda c: (c.lower() in ("other", "others"), -counts[c], c.lower()))
    return {c: counts[c] for c in order}


def load_bundles(apps):
    """site/bundles.json -> [{id, name, tagline, desc, apps: [app, ...]}]. An entry lists its apps
    by Apps/ folder slug (kept in that order) and/or matches them with a glob ("ky*", A-Z).
    Each app gets a["bundles"], so its page and search know which bundles it is in."""
    p = HERE / "bundles.json"
    if not p.exists():
        return []
    by_slug = {a["slug"]: a for a in apps}
    out = []
    for b in json.loads(p.read_text(encoding="utf-8")):
        picked = []
        for s in b.get("apps") or []:
            if s in by_slug:
                picked.append(by_slug[s])
            else:
                warn(f"bundles.json {b['id']}: no app '{s}' in Apps/")
        if b.get("match"):
            picked += [a for a in apps if fnmatch.fnmatch(a["slug"], b["match"]) and a not in picked]
        if len(picked) < 2:
            warn(f"bundles.json {b['id']}: fewer than 2 apps, skipped")
            continue
        out.append({**b, "apps": picked})
    for a in apps:
        a["bundles"] = [b for b in out if a in b["apps"]]
    return out


def search_index(apps):
    """search.json for the home search box: name, slug, category, tagline, keywords, icon, stars and bundle
    names (what an app card's data-q matches). Fetched the first time the box gets focus."""
    # f is the icon's path; w=1 when the page should load it through wsrv.nl (as icon_cdn does)
    return js([{"n": a["name"], "s": a["slug"], "c": a["category"], "d": a["desc"], "f": a["icon_url"],
                **({"kw": a["keywords"]} if a["keywords"] else {}),
                "w": int(a["icon_cdn"].startswith("https://wsrv.nl/")), "k": a.get("stars") or 0,
                **({"b": [b["name"] for b in a["bundles"]]} if a.get("bundles") else {})}
               for a in apps])


def enrich_index(out, apps):
    """Adds stars, forks, added, updated and featured (and a missing thumbnail, from the app's
    meta.json) to each app in out/index.json, the catalog
    the build-appstore action wrote before this script. IceDash sorts and features apps with them;
    other readers ignore the extra keys. Does nothing when there is no index.json (local builds)."""
    p = out / "index.json"
    if not p.exists():
        return
    idx = json.loads(p.read_text(encoding="utf-8"))
    by_id = {a["store_id"]: a for a in apps}
    missing = []
    for entry in idx.get("apps") or []:
        a = by_id.get(entry.get("id"))
        if not a:
            missing.append(entry.get("id"))
            continue
        for k in ("stars", "forks"):
            if a.get(k) is not None:
                entry[k] = a[k]
        entry["added"], entry["updated"] = a["added"], a["updated"]
        entry["featured"] = a["featured"]
        # the action leaves thumbnail empty for some apps that do have screenshots: use the first
        if not entry.get("thumbnail"):
            mp = out / str(entry.get("meta_url") or "").lstrip("/")
            try:
                shots = json.loads(mp.read_text(encoding="utf-8")).get("screenshot_link") or []
            except (OSError, ValueError):
                shots = []
            if shots:
                entry["thumbnail"] = shots[0]
    if missing:
        warn(f"index.json: no Apps folder for {', '.join(map(str, missing))}")
    p.write_text(json.dumps(idx, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def github_repo(url):
    """"owner/repo" for a github.com link, else ""."""
    m = re.match(r"https?://github\.com/([\w.-]+)/([\w.-]+)", url or "")
    return f"{m.group(1)}/{m.group(2).removesuffix('.git')}" if m else ""


def github_stats(apps):
    """{owner/repo: {"stars": n, "forks": n}} for the apps' upstream projects. Cached in .cache/ for
    12 hours so local rebuilds do not hit the API rate limit; uses $GITHUB_TOKEN when set (as in
    GitHub Actions). Set ICESTORE_NO_STARS=1 to skip. Any failure just leaves the star chip out."""
    if os.environ.get("ICESTORE_NO_STARS"):
        return {}
    cache_file = ROOT / ".cache" / "github-stats.json"
    try:
        cache = json.loads(cache_file.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        cache = {}
    stats = cache.get("repos", {})
    repos = sorted({r for r in (github_repo(a["src"]) for a in apps) if r})
    if time.time() - cache.get("time", 0) < 12 * 3600 and all(r in stats for r in repos):
        return stats

    headers = {"Accept": "application/vnd.github+json", "User-Agent": "IceStore-site-build"}
    if os.environ.get("GITHUB_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GITHUB_TOKEN"]

    def get(repo):
        try:
            req = urllib.request.Request(f"https://api.github.com/repos/{repo}", headers=headers)
            with urllib.request.urlopen(req, timeout=8) as r:
                d = json.load(r)
                return repo, {"stars": int(d["stargazers_count"]), "forks": int(d["forks_count"])}
        except Exception:
            return repo, None

    with ThreadPoolExecutor(8) as pool:
        got = {r: n for r, n in pool.map(get, repos) if n is not None}
    if not got:
        warn("could not fetch GitHub stars (offline or rate limited); using the cached numbers")
        return stats
    stats.update(got)
    try:
        cache_file.parent.mkdir(exist_ok=True)
        cache_file.write_text(json.dumps({"time": time.time(), "repos": stats}), encoding="utf-8")
    except OSError:
        pass
    return stats


def parse_day(s):
    try:
        return datetime.date.fromisoformat(str(s)[:10])
    except ValueError:
        return None


def app_time(a):
    """When the app last changed: git (version bump) first, then x-casaos update_at, as a UTC datetime."""
    if a.get("updated"):
        return datetime.datetime.fromtimestamp(a["updated"], datetime.timezone.utc)
    d = parse_day(a["update_at"])
    return datetime.datetime(d.year, d.month, d.day, tzinfo=datetime.timezone.utc) if d else None


def feed(apps, cfg, n=None):
    """feed.xml: an Atom feed of every app (or the n most recent), newest added or updated first. Each version is its
    own entry, so feed readers show an app again when it gets a new version."""
    base = cfg["base_url"]
    dated = sorted(((app_time(a), a) for a in apps if app_time(a)), key=lambda x: x[0], reverse=True)[:n]
    now = datetime.datetime.now(datetime.timezone.utc)
    iso = lambda t: t.replace(microsecond=0).isoformat().replace("+00:00", "Z")
    entries = []
    for t, a in dated:
        url = f'{base}app/{a["slug"]}/'
        v = a["app_version"]
        title = f'{a["name"]} {v}' if v else a["name"]
        cat = f'<category term="{e(a["category"])}"/>' if a["category"] else ""
        entries.append(
            f'  <entry>\n    <title>{e(title)}</title>\n    <link href="{e(url)}"/>\n'
            f'    <id>{e(url)}#v{e(v or iso(t))}</id>\n    <updated>{iso(t)}</updated>\n'
            f'    <summary>{e(a["desc"])}</summary>\n    {cat}\n  </entry>')
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n<feed xmlns="http://www.w3.org/2005/Atom">\n'
        f'  <title>{e(cfg["site_name"])} – new and updated apps</title>\n'
        f'  <subtitle>{e(cfg["tagline"])}</subtitle>\n'
        f'  <link href="{e(base)}feed.xml" rel="self"/>\n  <link href="{e(base)}"/>\n'
        f'  <id>{e(base)}</id>\n  <updated>{iso(dated[0][0] if dated else now)}</updated>\n'
        f'  <author><name>{e(cfg["author"])}</name><uri>{e(cfg["author_url"])}</uri></author>\n'
        + "\n".join(entries) + "\n</feed>\n")


def sitemap(apps, bundles, base):
    """sitemap.xml. lastmod is when an app last changed (git); for a list page, the newest of its apps."""
    def url(path, freq, prio, items=()):
        ts = max((a.get("updated") or a.get("added") or 0 for a in items), default=0)
        mod = f"<lastmod>{day_label(ts)[1]}</lastmod>" if ts else ""
        return f"  <url><loc>{e(base)}{path}</loc>{mod}<changefreq>{freq}</changefreq><priority>{prio}</priority></url>"

    urls = [url("", "weekly", "1.0", apps), url("apps/", "weekly", "0.9", apps), url("roadmap/", "weekly", "0.5"),
            url("whats-new/", "daily", "0.7", apps), url("app-badge/", "monthly", "0.4")]
    urls += [url(p + "/", "monthly", "0.4") for p, *_ in HELP_PAGES]
    if bundles:
        urls.append(url("bundles/", "weekly", "0.8", [a for b in bundles for a in b["apps"]]))
        urls += [url(f'bundles/{b["id"]}/', "monthly", "0.7", b["apps"]) for b in bundles]
    urls += [url(f'app/{a["slug"]}/', "monthly", "0.8", [a]) for a in apps]
    return ('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
            + "\n".join(urls) + "\n</urlset>\n")


def redirect_page(target, base):
    """A tiny page that sends the visitor on, for folders that have no page of their own."""
    t = e(target)
    return ('<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n'
            f'<title>Redirecting…</title>\n<meta name="robots" content="noindex">\n'
            f'<link rel="canonical" href="{e(base)}">\n<meta http-equiv="refresh" content="0; url={t}">\n'
            f'<script>location.replace("{t}")</script>\n</head>\n'
            f'<body><p><a href="{t}">Go to the homepage</a></p></body>\n</html>\n')


# ---------------------------------------------------------------- the website's data

MEM_UNITS = {"": 1, "b": 1, "k": 1024, "kb": 1024, "m": 1024**2, "mb": 1024**2, "g": 1024**3, "gb": 1024**3}


def mem_bytes(v):
    """'512M' -> 536870912 (0 when it cannot be read)."""
    m = re.fullmatch(r"\s*([\d.]+)\s*([kmgKMG]?[bB]?)\s*", str(v or ""))
    return int(float(m.group(1)) * MEM_UNITS[m.group(2).lower()]) if m else 0


def requirements(a):
    """{ml: memory limit, mr: memory reserved, cl: CPU limit} summed over the compose file's
    services, for the app page and the memory filter. ml is left out when a service has no limit."""
    try:
        svcs = (yaml.safe_load(a["compose"]) or {}).get("services") or {}
    except yaml.YAMLError:
        return None
    lim = res = 0
    cpu, nolim = 0.0, False
    for sv in svcs.values():
        sv = sv or {}
        r = (sv.get("deploy") or {}).get("resources") or {}
        l = mem_bytes((r.get("limits") or {}).get("memory") or sv.get("mem_limit"))
        lim += l
        nolim = nolim or not l
        res += mem_bytes((r.get("reservations") or {}).get("memory") or sv.get("mem_reservation"))
        try:
            cpu += float((r.get("limits") or {}).get("cpus") or 0)
        except (TypeError, ValueError):
            pass
    out = {}
    if lim and not nolim:
        out["ml"] = lim
    if res:
        out["mr"] = res
    if cpu > 0:
        out["cl"] = round(cpu, 2)
    return out or None


def open_image(path):
    """An icon as an RGBA Pillow image (the first frame of a GIF); an SVG through rsvg-convert
    when it is installed. None when it cannot be read."""
    from PIL import Image
    try:
        if path.suffix.lower() == ".svg":
            if not shutil.which("rsvg-convert"):
                return None
            png = subprocess.run(["rsvg-convert", "-w", "192", "-h", "192", "--keep-aspect-ratio", str(path)],
                                 capture_output=True, check=True).stdout
            im = Image.open(io.BytesIO(png))
        else:
            im = Image.open(path)
        im.seek(0)
        return im.convert("RGBA")
    except Exception:
        return None


def sprites(items, out, name, cell, cols, per):
    """Packs icons into WebP sheets (out/img/<name>-<n>.webp), per icons a sheet, cols to a row,
    each centred in a cell x cell square. items: [(key, path or None)]. Returns {key: index}, where
    index // per is the sheet and index % per the place on it; icons that cannot be read are left out."""
    from PIL import Image
    loaded = [(k, open_image(p) if p else None) for k, p in items]
    loaded = [(k, im) for k, im in loaded if im is not None]
    (out / "img").mkdir(parents=True, exist_ok=True)
    where = {}
    for s in range(0, len(loaded), per):
        part = loaded[s:s + per]
        sheet = Image.new("RGBA", (cols * cell, math.ceil(len(part) / cols) * cell), (0, 0, 0, 0))
        for j, (k, im) in enumerate(part):
            im.thumbnail((cell, cell), Image.LANCZOS)
            sheet.paste(im, ((j % cols) * cell + (cell - im.width) // 2, (j // cols) * cell + (cell - im.height) // 2), im)
            where[k] = s + j
        sheet.save(out / "img" / f"{name}-{s // per}.webp", "WEBP", quality=82, method=6)
    return where


SHOT_W, SHOT_H, SHOT_Q = 800, 1000, 56   # change these and the cache starts again


def encode_shot(job):
    """One screenshot to WebP: at most SHOT_W wide, the top SHOT_H kept. Returns (width, height) or None."""
    from PIL import Image
    src, dst = job
    try:
        im = Image.open(src)
        im.seek(0)
        im = im.convert("RGB")
        if im.width > SHOT_W:
            im = im.resize((SHOT_W, round(im.height * SHOT_W / im.width)), Image.LANCZOS)
        if im.height > SHOT_H:
            im = im.crop((0, 0, im.width, SHOT_H))
        im.save(dst, "WEBP", quality=SHOT_Q, method=6)
        return im.width, im.height
    except Exception:
        return None


def screenshots(apps, out):
    """out/shots/<folder>-<n>.webp for every app's screenshots. Each WebP is kept in
    .cache/site-shots/ under a hash of its source and the settings above, so a build only encodes
    new or changed ones. Returns {slug: [[file, width, height], ...]}."""
    from PIL import Image
    cache = ROOT / ".cache" / "site-shots"
    cache.mkdir(parents=True, exist_ok=True)
    (out / "shots").mkdir(parents=True, exist_ok=True)
    tag = f"{SHOT_W}x{SHOT_H}q{SHOT_Q}".encode()
    plan, todo = {}, {}
    for a in apps:
        plan[a["slug"]] = []
        for n, f in enumerate(a["shots"], 1):
            if f.suffix.lower() == ".svg":
                continue
            key = hashlib.sha1(f.read_bytes() + tag).hexdigest()
            plan[a["slug"]].append((f'{a["folder"].name}-{n}.webp', cache / f"{key}.webp"))
            if not (cache / f"{key}.webp").exists():
                todo[cache / f"{key}.webp"] = f
    if todo:
        print(f"Encoding {len(todo)} screenshot(s)")
        with ProcessPoolExecutor() as pool:
            list(pool.map(encode_shot, [(str(src), str(dst)) for dst, src in todo.items()]))
    meta = {}
    for slug, files in plan.items():
        meta[slug] = []
        for name, cached in files:
            if not cached.exists():
                warn(f"{name}: the screenshot could not be read, left out")
                continue
            shutil.copyfile(cached, out / "shots" / name)
            with Image.open(cached) as im:
                meta[slug].append([name, im.width, im.height])
    used = {c.name for files in plan.values() for _, c in files}
    for c in cache.glob("*.webp"):   # drop screenshots no app uses any more
        if c.name not in used:
            c.unlink()
    return meta


def og_images(apps, out):
    """The link preview images: app/<slug>/og.jpg for every app (see og.py) and img/og.png with
    the live app count. Each app card is kept in .cache/site-og/ under a hash of what it shows,
    so a build only draws new or changed ones. Sets a["og"] for the apps that have one."""
    import og
    cache = ROOT / ".cache" / "site-og"
    cache.mkdir(parents=True, exist_ok=True)
    todo, plan = [], {}
    for a in apps:
        shot = next((p for p in a["shots"] if p.suffix.lower() != ".svg"), None)
        h = hashlib.sha1(og.VERSION.encode())
        for part in (a["name"], a["desc"], a["category"]):
            h.update(part.encode() + b"\0")
        for f in (a["icon"], shot):
            h.update(f.read_bytes() if f else b"-")
        cached = cache / f"{h.hexdigest()}.jpg"
        plan[a["slug"]] = cached
        if not cached.exists():
            todo.append((str(cached), a["name"], a["desc"], a["category"],
                         str(a["icon"]) if a["icon"] else None, str(shot) if shot else None))
    if todo:
        print(f"Drawing {len(todo)} link preview image(s)")
        with ProcessPoolExecutor() as pool:
            list(pool.map(og.app_card, todo, chunksize=8))
    for a in apps:
        cached = plan[a["slug"]]
        a["og"] = cached.exists()
        if a["og"]:
            shutil.copyfile(cached, out / "app" / a["slug"] / "og.jpg")
        else:
            warn(f'Apps/{a["folder"].name}: the link preview image could not be drawn')
    used = {c.name for c in plan.values()}
    for c in cache.glob("*.jpg"):   # drop cards no app uses any more
        if c.name not in used:
            c.unlink()
    # the most popular apps (GitHub stars, then Featured) for the scatter of icons
    popular = sorted((a for a in apps if a["icon"]), key=lambda a: (a.get("stars") or 0, a["featured"]), reverse=True)[:12]
    (out / "img").mkdir(parents=True, exist_ok=True)
    og.home_card(out / "img" / "og.png", len(apps), [(a["name"], a["icon"]) for a in popular])


def roadmap_planned(apps):
    """The roadmap.json entries that are not in the store yet, in file order. An entry is in the
    store when its GitHub repo matches an app's source link, or its slug matches an app."""
    items = json.loads((HERE / "roadmap.json").read_text(encoding="utf-8"))
    by_repo = {github_repo(a["src"]).lower() for a in apps if github_repo(a["src"])}
    slugs = {a["slug"] for a in apps}
    return [r for r in items if r.get("slug", "") not in slugs and github_repo(r["url"]).lower() not in by_repo]


def write_data(apps, bundles, out, have_pil):
    """data/*.json, the icon sheets and the screenshots the page (js/ice.js) reads."""
    data = out / "data"
    data.mkdir(parents=True, exist_ok=True)
    put = lambda name, obj: (data / name).write_text(js(obj), encoding="utf-8")

    where = sprites([(a["slug"], a["icon"]) for a in apps], out, "icons", 96, 12, 120) if have_pil else {}
    shots = screenshots(apps, out) if have_pil else {}
    rows, details = [], {}
    on = platform_apps(ROOT)
    for a in apps:
        req = requirements(a)
        row = {"s": a["slug"], "n": a["name"], "d": a["desc"], "c": a["category"], "kw": a["keywords"],
               "i": [where[a["slug"]] // 120, where[a["slug"]] % 120] if a["slug"] in where else None,
               "f": int(a["featured"]), "b": [b["id"] for b in a.get("bundles", [])],
               "ad": a["added"], "ud": a["updated"], "p": a["ports"][0] if a["ports"] else "",
               "x": int("arm64" in a["arch"])}
        if req and req.get("ml"):
            row["m"] = req["ml"]
        if a.get("stars") is not None:
            row["st"], row["fk"] = a["stars"], a["forks"] or 0
        rows.append(row)
        captions = a["captions"]
        details[a["slug"]] = {
            "img": a["image"], "ver": a["version"], "av": a["app_version"], "up": a["update_at"],
            "ports": a["ports"], "arch": a["arch"], "site": a["site"], "src": a["src"], "demo": a["demo"],
            "svcs": [list(s) for s in a["svcs"]], "env": [list(x) for x in a["env"]], "more": [list(m) for m in a["more"]],
            "md": a["intro_md"], "yml": a["compose"], "req": req,
            "pl": [p for p in ("portainer", "cosmos", "dockge", "komodo", "yacht") if a["slug"] in on.get(p, ())],
            "shots": [s + [captions[k] if k < len(captions) else ""] for k, s in enumerate(shots.get(a["slug"], []))]}
    # an app page fetches one of 16 files (the app's place in A-Z order, mod 16)
    for k in range(16):
        put(f"details-{k}.json", {a["slug"]: details[a["slug"]] for j, a in enumerate(apps) if j % 16 == k})

    # roadmap: the first 60 entries load first, the rest after
    planned = roadmap_planned(apps)
    since = roadmap_dates()
    icons = sprites([(n, HERE / "static" / "img" / "roadmap" / r["icon"] if r.get("icon") else None)
                     for n, r in enumerate(planned)], out, "plan", 72, 18, 324) if have_pil else {}
    plan = [{"n": r["name"], "c": r.get("category", ""), "d": r.get("desc", ""), "u": r["url"],
             "t": since.get(r["url"], 0), "i": icons.get(n)} for n, r in enumerate(planned)]
    put("roadmap-0.json", {"n": len(plan), "more": len(plan) > 60, "a": plan[:60]})
    put("roadmap-1.json", plan[60:])

    # apps.json goes last: it carries a version for every file the page loads after it (icon
    # sheets, details, roadmap), so the page asks for name?v=<hash>. Without it a browser could
    # keep an older icon sheet next to a newer apps.json, and once an app is added every icon
    # after it in A-Z order would show its neighbour's.
    files = sorted([*data.glob("details-*.json"), *data.glob("roadmap-*.json"),
                    *(out / "img").glob("icons-*.webp"), *(out / "img").glob("plan-*.webp")])
    put("apps.json", {"apps": rows, "cats": categories(apps), "syn": synonyms(),
                      "bundles": [{"id": b["id"], "n": b["name"], "t": b.get("tagline", ""), "a": [x["slug"] for x in b["apps"]]}
                                  for b in bundles],
                      "oses": [[i, n, logo] for i, n, logo in OSES],
                      "v": {f.relative_to(out).as_posix(): asset_version(f) for f in files}})


# ---------------------------------------------------------------- the website's pages

def asset_version(path):
    return hashlib.sha1(path.read_bytes()).hexdigest()[:10]


TITLE_MAX, DESC_MAX = 70, 160  # what search engines show before they cut a title or description


def clip(text, n):
    """text cut to at most n characters, at a word, with an ellipsis."""
    text = " ".join(str(text).split())
    if len(text) <= n:
        return text
    cut = text[:n - 1].rsplit(" ", 1)[0].rstrip(" ,;:.–-")
    return cut + "…"


def fit(n, *options):
    """The first option that is at most n characters long, else the last one clipped."""
    for o in options:
        if o and len(o) <= n:
            return o
    return clip(options[-1], n)


# Help pages built from js/ice.js: path, title, description
HELP_PAGES = [
    ("faq", "Questions and answers", "How to add IceStore, install apps, update them and fix common problems on ZimaOS, CasaOS, ReCasaOS, Homeio and MOS."),
    ("privacy", "Privacy", "What IceStore keeps on your device, what it never collects, and how to clear it."),
    ("terms", "Terms of use", "The terms for using the IceStore website and its community app store."),
]


def head_html(cfg, title, desc, url, ld, image=None, image_alt=None, noindex=False):
    """<title>, description, canonical link, link preview tags and structured data for one page."""
    base = cfg["base_url"]
    title, desc = clip(title, TITLE_MAX), clip(desc, DESC_MAX)
    domain = urlparse(base).netloc
    image = image or base + "img/og.png"
    alt = image_alt or f'{cfg["site_name"]}: self-hosted apps for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS'
    tags = [
        f"<title>{e(title)}</title>",
        f'<meta name="description" content="{e(desc)}">',
        '<meta name="robots" content="noindex">' if noindex else
        '<meta name="robots" content="index,follow,max-image-preview:large,max-snippet:-1,max-video-preview:-1">',
        f'<link rel="canonical" href="{e(url)}">',
        '<meta property="og:type" content="website">',
        f'<meta property="og:site_name" content="{e(cfg["site_name"])}">',
        f'<meta property="og:title" content="{e(title)}">',
        f'<meta property="og:description" content="{e(desc)}">',
        f'<meta property="og:url" content="{e(url)}">',
        f'<meta property="og:image" content="{e(image)}">',
        f'<meta property="og:image:alt" content="{e(alt)}">',
        '<meta name="twitter:card" content="summary_large_image">',
        f'<meta name="twitter:title" content="{e(title)}">',
        f'<meta name="twitter:description" content="{e(desc)}">',
        f'<meta name="twitter:image" content="{e(image)}">',
        f'<meta name="twitter:url" content="{e(url)}">',
        f'<meta name="twitter:domain" content="{e(domain)}">',
        f'<link rel="sitemap" type="application/xml" title="Sitemap" href="{e(base)}sitemap.xml">',
    ]
    if cfg.get("twitter"):
        handle = "@" + cfg["twitter"].lstrip("@")
        tags += [f'<meta name="twitter:site" content="{e(handle)}">', f'<meta name="twitter:creator" content="{e(handle)}">']
    if image.endswith(("img/og.png", "/og.jpg")):   # the images og.py draws
        tags[10:10] = ['<meta property="og:image:width" content="1200">', '<meta property="og:image:height" content="630">',
                       f'<meta property="og:image:type" content="image/{"png" if image.endswith(".png") else "jpeg"}">']
    if ld:
        tags.append(f'<script type="application/ld+json">{js(ld)}</script>')
    return "\n".join(tags)


def shell_page(shell, cfg, apps, route, head, noscript):
    """One page of the site: the same app (templates/shell.html, js/ice.js) opened at a route."""
    base = cfg["base_url"]
    boot = {"base": base, "path": urlparse(base).path or "/", "repo": cfg["repo"], "route": route,
            "title": cfg["title"], "custom": bool(cfg.get("custom_bundles"))}
    return (shell.replace("<!--BASEPATH-->", e(urlparse(base).path or "/"))
                 .replace("<!--HEAD-->", head)
                 .replace("<!--COUNT-->", str(len(apps)))
                 .replace("<!--NOSCRIPT-->", f"<noscript>{noscript}</noscript>" if noscript else "")
                 .replace("<!--BOOT-->", js(boot)))


def app_links(apps):
    return "".join(f'<li><a href="app/{a["slug"]}/">{e(a["name"])}</a>: {e(a["desc"])}</li>' for a in apps)


def write_pages(apps, bundles, cfg, out):
    shell = (TPL / "shell.html").read_text(encoding="utf-8")
    shell = (shell.replace("<!--CSSV-->", asset_version(STATIC / "css" / "ice.css"))
                  .replace("<!--JSV-->", asset_version(STATIC / "js" / "ice.js")))
    base, site = cfg["base_url"], cfg["site_name"]
    author = {"@type": "Person", "@id": base + "#author", "name": cfg["author"], "url": cfg["author_url"]}

    def write(path, route, head, noscript=""):
        dest = out / path
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(shell_page(shell, cfg, apps, route, head, noscript), encoding="utf-8")

    def crumbs(*trail):
        return {"@type": "BreadcrumbList", "itemListElement": [
            {"@type": "ListItem", "position": i, "name": n, "item": base + p} for i, (n, p) in enumerate(trail, 1)]}

    # home
    ld = {"@context": "https://schema.org", "@graph": [
        {"@type": "WebSite", "@id": base + "#website", "url": base, "name": site, "description": cfg["tagline"],
         "inLanguage": "en", "publisher": {"@id": base + "#author"},
         # lets search engines offer a search box for the site, which opens the apps page
         "potentialAction": {"@type": "SearchAction", "query-input": "required name=search_term_string",
                             "target": {"@type": "EntryPoint", "urlTemplate": base + "apps/?q={search_term_string}"}}},
        author]}
    by_cat = "".join(f'<h2>{e(c)}</h2><ul>{app_links([a for a in apps if a["category"] == c])}</ul>' for c in categories(apps))
    write("index.html", "", head_html(cfg, cfg["title"], cfg["description"], base, ld),
          f'<h1>{e(site)}</h1><p>{e(cfg["description"])}</p>'
          f'<p>Store link for ZimaOS: {e(cfg["zimaos_url"])}. For CasaOS, ReCasaOS and Homeio: {e(cfg["casaos_url"])}.</p>{by_cat}')

    # every app
    title = f"All {len(apps)} apps | {site}"
    desc = f"Every app in {site}, the community app store for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS."
    ld = {"@context": "https://schema.org", "@graph": [
        {"@type": "CollectionPage", "@id": base + "apps/", "url": base + "apps/", "name": "All apps", "description": desc,
         "inLanguage": "en", "isPartOf": {"@id": base + "#website"}},
        crumbs((site, ""), ("Apps", "apps/"))]}
    write("apps/index.html", "apps", head_html(cfg, title, desc, base + "apps/", ld),
          f'<h1>All {len(apps)} apps</h1><ul>{app_links(apps)}</ul>')

    # bundles
    if bundles:
        desc = f"Apps that work well together in {site}, grouped by what you want to run."
        write("bundles/index.html", "bundles", head_html(cfg, f"Bundles | {site}", desc, base + "bundles/", {
            "@context": "https://schema.org", "@graph": [crumbs((site, ""), ("Bundles", "bundles/"))]}),
              "<h1>Bundles</h1><ul>" + "".join(f'<li><a href="bundles/{b["id"]}/">{e(b["name"])}</a>: {e(b.get("tagline", ""))}</li>'
                                             for b in bundles) + "</ul>")
    for b in bundles:
        path = f'bundles/{b["id"]}/'
        desc = b.get("desc") or b.get("tagline") or f'{len(b["apps"])} apps that work well together.'
        write(path + "index.html", "b-" + b["id"],
              head_html(cfg, fit(TITLE_MAX, f'{b["name"]}: {len(b["apps"])} self-hosted apps | {site}',
                                 f'{b["name"]} | {site}'),
                        fit(DESC_MAX, desc, f'{b.get("tagline", "").rstrip(".")}. {len(b["apps"])} self-hosted apps that work well together, from {site}.',
                            b.get("tagline") or desc), base + path,
                        {"@context": "https://schema.org", "@graph": [
                            crumbs((site, ""), ("Bundles", "bundles/"), (b["name"], path))]}),
              f'<h1>{e(b["name"])}</h1><p>{e(desc)}</p><ul>{app_links(b["apps"])}</ul>')

    # one page per app (its icon, screenshots and compose file sit next to it)
    for a in apps:
        path, name = f'app/{a["slug"]}/', a["name"]
        url = base + path
        d = f'{a["desc"].rstrip(".")}.' if a["desc"] else ""
        desc = fit(DESC_MAX, f"{d} Install it on ZimaOS, CasaOS, ReCasaOS, Homeio or MOS from the {site} community app store.".strip(),
                   f"{d} Install it on ZimaOS, CasaOS, ReCasaOS, Homeio or MOS from {site}.".strip(),
                   f"{d} Install it on ZimaOS, CasaOS and more from {site}.".strip(),
                   d or f"{name} in the {site} community app store.")
        day = parse_day(a["update_at"])
        shot = url + a["shots"][0].name if a["shots"] and a["shots"][0].suffix.lower() in (".png", ".jpg", ".jpeg", ".webp") else None
        # the app's own link preview card (og_images), else its first screenshot
        image = url + "og.jpg" if a.get("og") else shot
        app_ld = {
            "@type": "SoftwareApplication", "name": name, "description": a["desc"] or desc, "url": url,
            "image": image or base + "img/og.png",
            **({"screenshot": shot} if shot else {}),
            "applicationCategory": APP_TYPES.get(a["category"].lower(), "UtilitiesApplication"),
            "operatingSystem": "Linux (Docker)",
            **({"keywords": ", ".join(a["keywords"])} if a["keywords"] else {}),
            **({"processorRequirement": ", ".join(a["arch"])} if a["arch"] else {}),
            **({"softwareVersion": a["app_version"]} if a["app_version"] else {}),
            **({"dateModified": str(day)} if day else {}),
            "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
            "author": {"@type": "Person", "name": cfg["author"], "url": cfg["author_url"]},
            "isPartOf": {"@id": base + "#website"},
        }
        ld = {"@context": "https://schema.org", "@graph": [app_ld, crumbs((site, ""), ("Apps", "apps/"), (name, path))]}
        links = "".join(f'<li><a href="{e(u)}">{t}</a></li>' for t, u in
                        (("Project site", a["site"]), ("Source", a["src"]), ("Docker Compose file", path + "docker-compose.yml")) if u)
        write(path + "index.html", "app-" + a["slug"],
              head_html(cfg, fit(TITLE_MAX, f"{name}: ZimaOS, CasaOS, ReCasaOS, Homeio and MOS app | {site}",
                                 f"{name}: self-hosted app for ZimaOS and CasaOS | {site}",
                                 f"{name} for ZimaOS and CasaOS | {site}", f"{name} | {site}"), desc, url, ld,
                        image, f"{name} on {site}"),
              f'<h1>{e(name)}</h1><p>{e(a["desc"])}</p>{a["intro"]}<ul>{links}</ul>')

    # app badges, roadmap, not found
    write("app-badge/index.html", "badge", head_html(
        cfg, f"App badges | {site}", f"Get a badge for any app in {site} to show in your README.", base + "app-badge/",
        {"@context": "https://schema.org", "@type": "WebPage", "name": "App badges", "url": base + "app-badge/",
         "isPartOf": {"@id": base + "#website"}}))
    write("roadmap/index.html", "roadmap", head_html(
        cfg, f"Roadmap | {site}", f"Apps planned for {site}.", base + "roadmap/",
        {"@context": "https://schema.org", "@type": "WebPage", "name": "Roadmap", "url": base + "roadmap/",
         "isPartOf": {"@id": base + "#website"}}),
          "<h1>Roadmap</h1><ul>" + "".join(f'<li><a href="{e(r["url"])}">{e(r["name"])}</a>: {e(r.get("desc", ""))}</li>'
                                           for r in roadmap_planned(apps)) + "</ul>")
    # what's new and the help pages
    recent = sorted(apps, key=lambda a: a.get("updated") or a.get("added") or 0, reverse=True)[:60]
    desc = f"Apps added to and updated in {site} recently, newest first."
    write("whats-new/index.html", "whats-new", head_html(
        cfg, f"What's new | {site}", desc, base + "whats-new/",
        {"@context": "https://schema.org", "@type": "WebPage", "name": "What's new", "url": base + "whats-new/",
         "isPartOf": {"@id": base + "#website"}}),
          f"<h1>What's new</h1><p>{e(desc)}</p><ul>{app_links(recent)}</ul>")
    for path, name, desc in HELP_PAGES:
        write(f"{path}/index.html", path, head_html(
            cfg, f"{name} | {site}", desc, f"{base}{path}/",
            {"@context": "https://schema.org", "@graph": [
                {"@type": "WebPage", "name": name, "url": f"{base}{path}/",
                 "isPartOf": {"@id": base + "#website"}}, crumbs((site, ""), (name, path + "/"))]}),
              f"<h1>{e(name)}</h1><p>{e(desc)}</p>")

    # saved apps and my bundle live in the visitor's browser: their own addresses, kept out of search
    for path, name, desc in (("saved", "Saved apps", f"The {site} apps you saved on this device."),
                             ("my-bundle", "My bundle", f"The {site} apps you picked, as one store link.")):
        write(f"{path}/index.html", path, head_html(cfg, f"{name} | {site}", desc, f"{base}{path}/", None, noindex=True),
              f"<h1>{e(name)}</h1><p>{e(desc)}</p>")

    # custom bundles (cloudflare/src/index.js): custom/?apps=a,b shows that store's links
    if cfg.get("custom_bundles"):
        desc = f"Pick any {site} apps and add just those as one store in ZimaOS, CasaOS, ReCasaOS or Homeio."
        write("custom/index.html", "custom", head_html(cfg, f"Custom bundle | {site}", desc, base + "custom/", None,
                                                       noindex=True),
              f"<h1>Custom bundle</h1><p>{e(desc)}</p>")

    write("404.html", "404", head_html(cfg, f"Page not found | {site}", "This page does not exist.", base + "404.html",
                                       None, noindex=True))


def service_worker():
    """sw.js. The old site registered a service worker here; this one takes its place, clears
    its caches and removes itself, so returning visitors get the current site."""
    return """/* IceStore no longer uses a service worker. This replaces the old one, clears its caches and removes itself. */
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.map(k => caches.delete(k)))).then(() => self.registration.unregister())));
"""


def manifest(cfg):
    return json.dumps({
        "name": cfg["site_name"], "short_name": cfg["site_name"], "description": cfg["tagline"],
        "start_url": "./", "scope": "./", "display": "standalone", "background_color": "#ffffff", "theme_color": "#084268",
        "icons": [
            {"src": "favicon/web-app-manifest-192x192.png", "sizes": "192x192", "type": "image/png", "purpose": "maskable"},
            {"src": "favicon/web-app-manifest-512x512.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"},
            {"src": "favicon/favicon.svg", "sizes": "any", "type": "image/svg+xml", "purpose": "any"},
        ],
    }, indent=2, ensure_ascii=False) + "\n"


# ---------------------------------------------------------------- main

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "_site"))
    ap.add_argument("--no-clean", action="store_true", help="keep what is already in the output folder")
    args = ap.parse_args()
    out = Path(args.out)

    cfg = dict(DEFAULTS)
    if (HERE / "site.json").exists():
        cfg.update(json.loads((HERE / "site.json").read_text(encoding="utf-8")))
    cfg["base_url"] = cfg["base_url"].rstrip("/") + "/"
    # real files with real extensions, so GitHub Pages serves the right content type
    cfg["zimaos_url"] = cfg["base_url"] + "store.json"
    cfg["casaos_url"] = cfg["recasaos_url"] = cfg["homeio_url"] = cfg["base_url"] + "store.zip"

    apps, errors = [], []
    for folder in sorted(p for p in (ROOT / "Apps").iterdir() if p.is_dir() and not p.name.startswith(".")):
        try:
            apps.append(load_app(folder))
        except Exception as ex:  # report every broken app at once
            errors.append(f"Apps/{folder.name}: {ex}")
    if errors:
        for msg in errors:
            print(f"::error::{msg}")
        sys.exit(1)
    apps.sort(key=lambda a: a["name"].lower())
    dates = git_dates()
    if not dates:
        warn("no git history: the Newest and Recently updated sorts fall back to A-Z")
    for a in apps:
        a["added"], a["updated"] = dates.get(a["folder"].name, (0, 0))
    stats = github_stats(apps)
    for a in apps:
        st = stats.get(github_repo(a["src"])) or {}
        a["stars"], a["forks"] = st.get("stars"), st.get("forks")
    for a in apps:
        a["icon_url"] = f'app/{a["slug"]}/{a["icon"].name}' if a["icon"] else ""
        # one 192px WebP per icon through wsrv.nl, for search.json
        a["icon_cdn"] = wsrv(cfg["base_url"] + a["icon_url"], w=192, h=192, output="webp", q=85) if a["icon"] else ""
    bundles = load_bundles(apps)
    have_pil = importlib.util.find_spec("PIL") is not None   # icon sheets and screenshots
    if not have_pil:
        warn("Pillow is not installed: the site has no icons or screenshots (pip install pillow)")

    if out.exists() and not args.no_clean:
        shutil.rmtree(out)
    out.mkdir(parents=True, exist_ok=True)
    if STATIC.exists():
        shutil.copytree(STATIC, out, dirs_exist_ok=True)
    (out / ".nojekyll").write_text("")
    enrich_index(out, apps)

    for a in apps:
        dest = out / "app" / a["slug"]
        dest.mkdir(parents=True, exist_ok=True)
        # the original icon and screenshots keep their old addresses (app/<slug>/icon.png ...)
        for f in ([a["icon"]] if a["icon"] else []) + a["shots"]:
            shutil.copy(f, dest / f.name)
        # the compose file as shown on the page (passwords already replaced), for the download button
        (dest / "docker-compose.yml").write_text(a["compose"] + "\n", encoding="utf-8", newline="\n")
    write_data(apps, bundles, out, have_pil)
    if have_pil:
        og_images(apps, out)
    write_pages(apps, bundles, cfg, out)
    # /app/ has no page of its own: send people to the homepage
    (out / "app" / "index.html").write_text(redirect_page("../", cfg["base_url"]), encoding="utf-8")
    # custom domain: keep it with the site (GitHub Pages reads it from the repo settings too)
    host = re.match(r"https?://([^/]+)/$", cfg["base_url"])
    if host and not host.group(1).endswith("github.io"):
        (out / "CNAME").write_text(host.group(1) + "\n", encoding="utf-8")
    (out / "sitemap.xml").write_text(sitemap(apps, bundles, cfg["base_url"]), encoding="utf-8")
    (out / "robots.txt").write_text(f'User-agent: *\nAllow: /\n\nSitemap: {cfg["base_url"]}sitemap.xml\n', encoding="utf-8")
    (out / "manifest.webmanifest").write_text(manifest(cfg), encoding="utf-8")
    # browsers ask for /favicon.ico on their own, so keep a copy at the root too
    shutil.copyfile(STATIC / "favicon" / "favicon.ico", out / "favicon.ico")
    (out / "feed.xml").write_text(feed(apps, cfg), encoding="utf-8")
    (out / "search.json").write_text(search_index(apps), encoding="utf-8")
    (out / "sw.js").write_text(service_worker(), encoding="utf-8")
    print(f"Built {len(apps)} app page(s) into {out}")


if __name__ == "__main__":
    main()
