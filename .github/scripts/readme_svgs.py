#!/usr/bin/env python3
"""Draw the top of README.md as SVGs that look like the website's home page.

    pip install -r site/requirements.txt pillow fonttools
    python .github/scripts/readme_svgs.py
    python .github/scripts/readme_svgs.py --out /tmp/readme --no-readme   # preview only

GitHub shows README SVGs as plain images: animation works, but links, scripts, web
fonts and outside images inside them do not. So the site's fonts are turned into
outlines, icons are embedded, and each clickable part is its own SVG wrapped in a
link in README.md.

Every piece is cut from one 1000-unit-wide page, so at their README width they stack
into one picture, in the site's glacier look:

  readme/hero.svg        glacier hero, like the home OG image: centred logo, headline with
                         the OS name taking turns, floating app icons and the "Works with" row
  readme/categories.svg  "Browse by category": the site's nine shelves with app counts
  readme/bundles.svg     the first six bundles from site/bundles.json
  readme/help.svg        glacier footer: "Missing an app?", numbers and credits

The pictures no longer list every app (that was over 9 MB at 1480 apps), so their size
stays about the same as the store grows.

README.md is rewritten between the README-SVGS markers.
"""
import argparse
import base64
import functools
import html
import io
import json
import math
import os
import re
import shutil
import sys
import urllib.parse
import urllib.request
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "site"))
from build import DEFAULTS, HERE as SITE, OSES, categories, git_dates, hue, load_app, load_bundles  # noqa: E402

OUT = ROOT / "readme"
README = ROOT / "README.md"
START, END = "<!-- README-SVGS:START -->", "<!-- README-SVGS:END -->"
CACHE = Path(os.environ.get("ICESTORE_CACHE", Path.home() / ".cache" / "icestore-readme"))
FONTS_REV = "e7db6ca603fd4862010383ff17ffd6cc4ffac1c0"  # google/fonts commit, so the outlines never change by surprise
FONTS = {  # the site's IBM Plex Sans (site/fonts) and IBM Plex Mono
    "regular": SITE / "fonts" / "IBMPlexSans-Regular.woff",
    "medium": SITE / "fonts" / "IBMPlexSans-Medium.woff",
    "semi": SITE / "fonts" / "IBMPlexSans-SemiBold.woff",
    "mono": "ibmplexmono/IBMPlexMono-Regular.ttf",
    "mono-medium": "ibmplexmono/IBMPlexMono-Medium.ttf",
}

# colours from site/static/css/ice.css (dark theme, glacier hero and footer)
GLACIER = ["#084268", "#084b77", "#075487", "#0c6098", "#176eaa", "#237ebc", "#2f8fcf"]
# the middle sections follow the viewer's light or dark setting: these dark colours are swapped for
# CSS variables (see themed()), with the site's light values under prefers-color-scheme: light
THEME = {  # dark colour: (variable, light colour)
    "#0b1318": ("bg", "#ffffff"), "#111c23": ("bg2", "#f3f8fb"), "#e8f3fa": ("ink", "#0c1a24"),
    "#a9bdcb": ("ink2", "#40535f"), "#839aaa": ("ink3", "#61737f"), "rgba(200,230,250,.1)": ("line", "rgba(12,43,64,.11)"),
    "#7cc4f4": ("link", "#0a70b4"), "#8ab4ff": ("c1", "#2459bd"), "#ff9e6e": ("c2", "#b3440f"), "#b49cff": ("c3", "#6342c9"),
    "#5fd0e3": ("c4", "#09707f"), "#ff8cbc": ("c5", "#b0245f"), "#74d98a": ("c6", "#2b7a3b"), "#ffc46b": ("c7", "#985300"),
    "#5fe0b8": ("c8", "#0a7253"), "#a9bccb": ("c9", "#4a5e6e"), "SHINE": ("shine", "#0b5e96"),
}
TAPE, FROST, SOFT = "#c9e9ff", "#5cb8f5", "rgba(240,249,255,.82)"
BG, BG2 = "#0b1318", "#111c23"
INK, INK2, INK3 = "#e8f3fa", "#a9bdcb", "#839aaa"
LINE, LINK = "rgba(200,230,250,.1)", "#7cc4f4"
L_INK = "#0c1a24"  # text on the white button
CAT = {  # icon, colour and the apps on its tile, like CI, CV and [data-c] on the site
    "Productivity": ("clipboard-check", "#8ab4ff", "excalidraw stirling-pdf syncthing affine nextcloud"),
    "Media": ("tv-minimal-play", "#ff9e6e", "jellyfin qbittorrent audiobookshelf photoprism sonarr"),
    "Developer": ("square-terminal", "#b49cff", "gitea penpot elasticsearch coolify nginx"),
    "Networking": ("globe", "#5fd0e3", "adguard-home caddy uptime-kuma authentik searxng"),
    "AI": ("bot", "#ff8cbc", "ollama comfyui open-webui nextchat lobehub"),
    "Home": ("house", "#74d98a", "home-assistant mealie node-red frigate tandoor"),
    "Social": ("messages-square", "#ffc46b", "ghost discourse rocketchat halo mumble"),
    "Finance": ("wallet", "#5fe0b8", "firefly-iii invoiceninja ghostfolio wealthfolio wallos"),
    "Others": ("blocks", "#a9bccb", "rclone metabase homepage changedetection kopia"),
}
CAT_DESC = {
    "Productivity": "Documents, notes, tasks and automation", "Media": "Films, music, photos and books",
    "Developer": "Code, databases, design and deployment", "Networking": "DNS, VPN, proxies and uptime checks",
    "AI": "Run models and chat on your own hardware", "Home": "Smart home, recipes and inventory",
    "Social": "Blogs, forums and team chat", "Finance": "Budgets, invoices and subscriptions",
    "Others": "Files, backups and web analytics",
}

W = 1000           # every piece is a slice of a page this wide
P = 40             # side padding
R = 24             # corner radius of the whole picture
STYLE = "@media(prefers-reduced-motion:reduce){*{animation:none!important}}"


def e(s):
    return html.escape(str(s))


def num(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "IceStore-readme-svgs"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


@functools.cache
def lucide():
    """The site's line icons (the I map at the top of site/static/js/ice.js)."""
    out = {}
    for line in (SITE / "static" / "js" / "ice.js").read_text(encoding="utf-8").splitlines()[:6]:
        if line.startswith(("const I = ", "Object.assign(I,")):
            out.update(json.loads(line[line.index("{"):line.rindex("}") + 1]))
    return out


# -- text as outlines ---------------------------------------------------------

class Face:
    def __init__(self, name):
        src = FONTS[name]
        if isinstance(src, str):
            src = CACHE / f"{FONTS_REV[:7]}-{Path(src).name}"
            if not src.exists():
                CACHE.mkdir(parents=True, exist_ok=True)
                src.write_bytes(fetch(f"https://raw.githubusercontent.com/google/fonts/{FONTS_REV}/ofl/{urllib.parse.quote(FONTS[name])}"))
        f = TTFont(src)
        self.cmap, self.glyphs, self.hmtx = f.getBestCmap(), f.getGlyphSet(), f["hmtx"]
        upm = f["head"].unitsPerEm
        self.upm, self.cap = upm, (getattr(f["OS/2"], "sCapHeight", 0) or upm * .7) / upm
        self.names = f.getGlyphOrder()
        self.order = {g: i for i, g in enumerate(self.names)}

    def gid(self, ch):
        return self.cmap.get(ord(ch)) or self.cmap[ord("?")]

    def width(self, s, size, track=0):
        return sum(self.hmtx[self.gid(c)][0] for c in s) * size / self.upm + track * size * max(len(s) - 1, 0)

    def d(self, s, size, x, y, track=0):
        pen, k = SVGPathPen(self.glyphs, ntos=num), size / self.upm
        for c in s:
            g = self.gid(c)
            self.glyphs[g].draw(TransformPen(pen, (k, 0, 0, -k, x, y)))
            x += self.hmtx[g][0] * k + track * size
        return pen.getCommands()

    @functools.cache
    def glyph(self, g):
        """Outline of one glyph in font units (y up), for <defs>."""
        pen = SVGPathPen(self.glyphs, ntos=lambda v: str(round(v)))
        self.glyphs[g].draw(pen)
        return pen.getCommands()


@functools.cache
def face(name):
    return Face(name)


def text(font, s, size, x, y, fill="#fff", anchor="start", track=0, extra=""):
    """Each glyph is drawn once in the picture's <defs> (see svg()) and placed here with <use>."""
    f = face(font)
    x -= {"start": 0, "middle": .5, "end": 1}[anchor] * f.width(s, size, track)
    k, adv, uses = size / f.upm, 0, ""
    for c in s:
        g = f.gid(c)
        if f.glyph(g):
            uses += f'<use href="#{font}.{f.order[g]}" x="{adv:.0f}"/>'
        adv += f.hmtx[g][0] + track * f.upm
    return f'<g fill="{fill}"{extra} transform="translate({num(x)},{num(y)}) scale({k:.5f},{-k:.5f})">{uses}</g>'


def tw(font, s, size, track=0):
    return face(font).width(s, size, track)


def glyph_defs(markup):
    """<path> for every glyph the picture places."""
    return "".join(f'<path id="{n}.{i}" d="{face(n).glyph(face(n).names[int(i)])}"/>'
                   for n, i in dict.fromkeys(re.findall(r'href="#([a-z-]+)\.(\d+)"', markup)))


def wrap(font, s, size, max_w, lines=2):
    """Break into at most `lines` lines; cut the last with … when it still does not fit."""
    f, words, out = face(font), s.split(), []
    while words and len(out) < lines:
        line = words.pop(0)
        while words and f.width(f"{line} {words[0]}", size) <= max_w:
            line += " " + words.pop(0)
        out.append(line)
    for i, line in enumerate(out):
        if f.width(line, size) > max_w or (i == len(out) - 1 and words):
            while line and f.width(line + "…", size) > max_w:
                line = line[:-1].rstrip()
            out[i] = line + "…"
    return out


# -- shapes ---------------------------------------------------------------------

def rect(x, y, w, h, rx=0, fill="none", stroke=None, extra=""):
    s = f' stroke="{stroke}"' if stroke else ""
    return f'<rect x="{num(x)}" y="{num(y)}" width="{num(w)}" height="{num(h)}" rx="{num(rx)}" fill="{fill}"{s}{extra}/>'


def icon(n, x, y, size, color, sw=1.6):
    """One of the site's line icons (24x24)."""
    return (f'<g transform="translate({num(x)},{num(y)}) scale({size / 24:.4f})" fill="none" stroke="{color}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{lucide()[n]}</g>')


def clip_round(w, h, rx_top, rx_bottom):
    """Path of a w x h box with its own corner radii (for rounding the picture's outer corners)."""
    t, b = rx_top, rx_bottom
    return (f'M0,{t} A{t},{t} 0 0 1 {t},0 H{num(w - t)} A{t},{t} 0 0 1 {num(w)},{t} V{num(h - b)} '
            f'A{b},{b} 0 0 1 {num(w - b)},{num(h)} H{b} A{b},{b} 0 0 1 0,{num(h - b)} Z')


def picture(data, px=96, bg=(255, 255, 255)):
    """Square-cropped WebP data URI on a plain backdrop; an SVG logo is embedded as it is."""
    if data.lstrip()[:5] in (b"<svg ", b"<?xml"):
        return "data:image/svg+xml;base64," + base64.b64encode(data).decode()
    im = Image.open(io.BytesIO(data)).convert("RGBA")
    s = min(im.size)
    l, t = (im.width - s) // 2, (im.height - s) // 2
    im = im.crop((l, t, l + s, t + s)).resize((px, px), Image.LANCZOS)
    back = Image.new("RGBA", im.size, (*bg, 255))
    back.alpha_composite(im)
    buf = io.BytesIO()
    back.convert("RGB").save(buf, "WEBP", quality=82, method=6)
    return "data:image/webp;base64," + base64.b64encode(buf.getvalue()).decode()


def app_icon(name, uri, x, y, s, uid, rx=None):
    """The icon, or the site's letter tile in the app's colour when there is none."""
    rx = s * .24 if rx is None else rx
    if uri:
        return (f'<clipPath id="c{uid}"><rect x="{num(x)}" y="{num(y)}" width="{num(s)}" height="{num(s)}" rx="{num(rx)}"/></clipPath>'
                f'<image href="{uri}" x="{num(x)}" y="{num(y)}" width="{num(s)}" height="{num(s)}" clip-path="url(#c{uid})"/>')
    h = hue(name)
    return (f'<linearGradient id="p{uid}" x2="1" y2="1"><stop stop-color="hsl({196 + h * .5:.1f},70%,46%)"/>'
            f'<stop offset="1" stop-color="hsl({212 + h * .4:.1f},70%,32%)"/></linearGradient>'
            + rect(x, y, s, s, rx, f"url(#p{uid})")
            + text("semi", name[:1].upper(), s * .44, x + s / 2, y + s / 2 + s * .44 * .36, anchor="middle"))


def glacier_defs(h, gid="gc"):
    """The site's --glacier: a 165deg ramp from deep to bright cobalt."""
    stops = "".join(f'<stop offset="{i / (len(GLACIER) - 1):.3f}" stop-color="{c}"/>' for i, c in enumerate(GLACIER))
    dx = math.tan(math.radians(15)) * h / 2
    return (f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" x1="{num(W / 2 - dx)}" y1="0" '
            f'x2="{num(W / 2 + dx)}" y2="{num(h)}">{stops}</linearGradient>')


def stars(h, seed, count=70, twinkle=10):
    """The hero's dot field: a fixed scatter of small dots, a few of them twinkling."""
    out, x = "", seed
    for i in range(count):
        x = (x * 1103515245 + 12345) % 2 ** 31
        cx, cy = x % W, (x // W) % int(h)
        r = .7 + (x % 7) / 10
        if i < twinkle:
            out += (f'<circle class="tw" style="animation-delay:{(i * .37) % 3.2:.2f}s" cx="{cx}" cy="{cy}" '
                    f'r="{r + .6:.1f}" fill="#cdebff"/>')
        else:
            out += f'<circle cx="{cx}" cy="{cy}" r="{r:.1f}" fill="#cdebff" fill-opacity="{.25 + (x % 5) / 12:.2f}"/>'
    return out


def themed(markup):
    """fill="#0b1318" and the like become style="fill:var(--bg)", so light mode can swap them."""
    def tag(m):
        t, props = m.group(0), []
        def attr(a):
            v = THEME.get(a.group(2))
            if not v:
                return a.group(0)
            props.append(f"{a.group(1)}:var(--{v[0]})")
            return ""
        t = re.sub(r' (fill|stroke|stop-color)="([^"]+)"', attr, t)
        if not props:
            return t
        if ' style="' in t:
            return t.replace(' style="', f' style="{";".join(props)};', 1)
        end = "/>" if t.endswith("/>") else ">"
        return t[:-len(end)] + f' style="{";".join(props)}"' + end
    return re.sub(r"<[a-zA-Z][^>]*>", tag, markup)


def theme_css():
    dark = ";".join(f"--{v}:{'#fff' if k == 'SHINE' else k}" for k, (v, _) in THEME.items())
    light = ";".join(f"--{v}:{lc}" for v, lc in THEME.values())
    return f":root{{{dark}}}@media(prefers-color-scheme:light){{:root{{{light}}}}}"


def svg(w, h, body, style="", defs="", clip=None, bg=BG):
    """A slice of the page: background, optional rounded outline, own <style>."""
    inner = themed(rect(0, 0, w, h, fill=bg)) + body
    defs = glyph_defs(defs + body) + defs
    if clip:
        defs += f'<clipPath id="pg"><path d="{clip}"/></clipPath>'
        inner = f'<g clip-path="url(#pg)">{inner}</g>'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{num(w)}" height="{num(h)}" viewBox="0 0 {num(w)} {num(h)}">'
            f'<style>{style}{STYLE}</style><defs>{defs}</defs>{inner}</svg>\n')


SHADOW = ('<filter id="bs" x="-20%" y="-30%" width="140%" height="180%"><feDropShadow dx="0" dy="1" stdDeviation="1" '
          'flood-color="#06314d" flood-opacity=".25"/></filter>')


# -- the pieces -----------------------------------------------------------------

def logo(x, y, s, color="#fff"):
    k = s / 26
    return (f'<g transform="translate({num(x)},{num(y)}) scale({k:.3f})"><rect x="1.5" y="1.5" width="23" height="23" rx="6" '
            f'fill="none" stroke="{color}" stroke-width="1.8"/><circle cx="9" cy="9" r="2" fill="{color}"/>'
            f'<circle cx="17" cy="9" r="2" fill="{color}"/><circle cx="9" cy="17" r="2" fill="{color}"/>'
            f'<rect x="14.6" y="14.6" width="4.8" height="4.8" rx="1" fill="{FROST}"/></g>')


# floating logos around the headline, in plain white: Simple Icons slug, then (x, y, size, turn, opacity)
SIMPLE_ICONS = "16.42.0"  # npm version of simple-icons (CC0), so the shapes never change by surprise
FLOAT = [("ollama", 92, 64, 40, -8, .7), ("immich", 150, 168, 46, 6, .9), ("adguard", 66, 296, 52, -5, .85),
         ("paperlessngx", 170, 420, 36, 8, .55),
         ("jellyfin", 868, 64, 40, 8, .7), ("gitea", 804, 168, 46, -6, .9), ("excalidraw", 882, 296, 52, 5, .85),
         ("ente", 794, 420, 36, -8, .55),
         # small and faint, further back
         ("nextcloud", 16, 160, 28, -6, .28), ("homeassistant", 300, 44, 26, 8, .28), ("grafana", 186, 290, 24, -8, .25),
         ("syncthing", 952, 160, 28, 6, .28), ("vaultwarden", 674, 44, 26, -8, .28), ("n8n", 790, 290, 24, 8, .25)]


@functools.cache
def brand(slug):
    """Path of a Simple Icons logo (24x24, one colour)."""
    f = CACHE / f"si-{SIMPLE_ICONS}-{slug}.svg"
    if not f.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        f.write_bytes(fetch(f"https://cdn.jsdelivr.net/npm/simple-icons@{SIMPLE_ICONS}/icons/{slug}.svg"))
    return re.search(r'<path d="([^"]+)"', f.read_text(encoding="utf-8")).group(1)


def browser(cx, y, url):
    """A small browser address bar with the site's address, under the "Works with" row."""
    bw, bh = 360, 50
    x = cx - bw / 2
    pre = "https://"
    ux = x + 46
    end = ux + tw("mono", pre, 14) + tw("mono-medium", url, 14)
    return (rect(x, y, bw, bh, 25, "rgba(3,26,42,.3)", "rgba(255,255,255,.2)", ' filter="url(#bs)"')
            + icon("shield-check", x + 20, y + bh / 2 - 8, 16, TAPE, 1.8)
            + text("mono", pre, 14, ux, y + bh / 2 + 5, "rgba(240,249,255,.55)")
            + text("mono-medium", url, 14, ux + tw("mono", pre, 14), y + bh / 2 + 5, "#fff")
            + rect(end + 3, y + bh / 2 - 8, 1.5, 16, 1, TAPE, extra=' class="cur"')
            + icon("arrow-right", x + bw - 34, y + bh / 2 - 8, 16, "rgba(255,255,255,.75)", 1.8))


def hero(apps, cfg, icons, oses, logos):
    h = 580
    n, cx0 = len(apps), W / 2
    # the logo and name, centred
    lw = 46 + 14 + tw("semi", cfg["site_name"], 30)
    lx = cx0 - lw / 2
    body = logo(lx, 34, 46) + text("semi", cfg["site_name"], 30, lx + 60, 68)

    # floating white logos behind the text, each bobbing on its own clock
    fl = ""
    for j, (slug, x, y, z, rot, op) in enumerate(FLOAT):
        fl += (f'<g class="fl" style="animation-duration:{6 + j % 4 * 1.4:.1f}s;animation-delay:-{j * 1.7:.1f}s">'
               f'<g transform="translate({x},{y}) rotate({rot} {z / 2} {z / 2}) scale({z / 24:.3f})" opacity="{op}" filter="url(#fs)">'
               f'<path fill="#fff" d="{brand(slug)}"/></g></g>')
    body = fl + body

    # headline "1480 apps for / ZimaOS server / you run at home", centred; the OS name rises in,
    # its underline draws, and " server" slides to sit after it
    fs, lh, y1 = 58, 66, 188
    words = [(i, name) for i, name, _ in oses]
    k = len(words)
    cyc, a = STEP * k, 100 / k
    tr = .6 / cyc * 100  # one transition, in % of the loop
    body += text("semi", f"{n} apps for", fs, cx0, y1, anchor="middle", track=-.02)
    widths = [tw("semi", name, fs, -.02) for _, name in words]
    sw_w = tw("semi", " server", fs, -.02)
    starts = [cx0 - (w + sw_w) / 2 for w in widths]
    sw = ""
    for j, (_, word) in enumerate(words):
        sw += (f'<g class="sw" style="animation-delay:{j * STEP - .6:.1f}s">' + text("semi", word, fs, starts[j], y1 + lh, TAPE, track=-.02)
               + "</g>" + rect(starts[j] + 1, y1 + lh + 10, widths[j] - 3, 5, 2.5, FROST, extra=f' class="ul" style="animation-delay:{j * STEP - .35:.2f}s"'))
    sv = "".join(f"{j * a:.2f}%,{(j + 1) * a - tr:.2f}%{{transform:translateX({starts[j] + widths[j] - starts[0] - widths[0]:.1f}px)}}" for j in range(k))
    sv += "100%{transform:none}"
    body += (f'<clipPath id="swc"><rect x="0" y="{y1 + 4}" width="{W}" height="{lh + 18}"/></clipPath>'
             f'<g clip-path="url(#swc)">{sw}</g>'
             '<g class="sv">' + text("semi", " server", fs, starts[0] + widths[0], y1 + lh, track=-.02) + "</g>")
    body += text("semi", "you run at home", fs, cx0, y1 + 2 * lh, anchor="middle", track=-.02)

    # "Works with": every platform; the app-store system named in the headline lights up
    allos = [(i, name) for i, name, _ in OSES]
    z, g = 44, 12
    rw = len(allos) * z + (len(allos) - 1) * g
    rx0, ry0 = cx0 - rw / 2, y1 + 2 * lh + 52
    ids = [i for i, _ in words]
    for j, (i, name) in enumerate(allos):
        x = rx0 + j * (z + g)
        tile = rect(x, ry0, z, z, 11, "#fff", extra=' filter="url(#bs)"') + app_icon(name, logos.get(i, ""), x + 7, ry0 + 7, z - 14, f"w{i}", 4)
        if i in ids:
            m = ids.index(i)
            body += (f'<g class="os" style="animation-delay:{m * STEP - .6:.1f}s;transform-origin:{x + z / 2}px {ry0 + z / 2}px">'
                     f'{tile}</g>')
        else:
            body += f'<g opacity=".6">{tile}</g>'

    # then the one link, as a browser address bar
    body += text("regular", "Free, open source and one link to add", 20, cx0, ry0 + z + 48, SOFT, "middle")
    body += browser(cx0, ry0 + z + 70, cfg["base_url"].split("//")[1].rstrip("/"))
    defs = (glacier_defs(h) + SHADOW
            + '<filter id="fs" x="-60%" y="-60%" width="220%" height="220%"><feDropShadow dx="0" dy="0" stdDeviation="1.2" '
              'flood-color="#9fdcff" flood-opacity=".55"/></filter>'
            + '<radialGradient id="hl" cx=".5" cy=".35" r=".6"><stop stop-color="#fff" stop-opacity=".12"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'
            + '<pattern id="dots" width="22" height="22" patternUnits="userSpaceOnUse"><circle cx="11" cy="11" r=".9" fill="#cdebff" fill-opacity=".22"/></pattern>')
    ease = "cubic-bezier(.65,0,.35,1)"
    style = (".tw{animation:tw 3.2s ease-in-out infinite}@keyframes tw{0%,100%{opacity:.15}50%{opacity:1}}"
             ".cur{animation:bl 1.1s steps(1) infinite}@keyframes bl{50%{opacity:0}}"
             ".fl{transform-box:fill-box;transform-origin:center;animation:fl 6s ease-in-out infinite}"
             "@keyframes fl{0%,100%{transform:translateY(0) rotate(0) scale(1)}25%{transform:translateY(-9px) rotate(4deg) scale(1.04)}"
             "50%{transform:translateY(-2px) rotate(0) scale(1)}75%{transform:translateY(7px) rotate(-4deg) scale(.97)}}"
             f".sw{{opacity:0;animation:sw {cyc:.1f}s {ease} infinite both}}"
             f"@keyframes sw{{0%{{opacity:0;transform:translateY(40px)}}{tr:.2f}%,{a:.2f}%{{opacity:1;transform:none}}"
             f"{a + tr:.2f}%,100%{{opacity:0;transform:translateY(-40px)}}}}"
             f".ul{{transform-box:fill-box;transform-origin:left;transform:scaleX(0);animation:ul {cyc:.1f}s cubic-bezier(.22,1,.36,1) infinite both}}"
             f"@keyframes ul{{0%{{transform:scaleX(0)}}{tr * .9:.2f}%,{a + tr * .1:.2f}%{{transform:scaleX(1);transform-origin:left}}"
             f"{a + tr * .6:.2f}%,100%{{transform:scaleX(0);transform-origin:right}}}}"
             f".sv{{animation:sv {cyc:.1f}s {ease} infinite}}@keyframes sv{{{sv}}}"
             f".os{{opacity:.6;animation:os {cyc:.1f}s {ease} infinite both}}"
             f"@keyframes os{{0%{{transform:none;opacity:.6}}{tr:.2f}%,{a:.2f}%{{transform:translateY(-6px) scale(1.14);opacity:1}}{a + tr:.2f}%,100%{{transform:none;opacity:.6}}}}"
             "@media(prefers-reduced-motion:reduce){.sw:first-of-type,.ul:first-of-type{opacity:1;transform:none}}")
    full = (rect(0, 0, W, h, fill="url(#gc)") + rect(0, 0, W, h, fill="url(#dots)") + rect(0, 0, W, h, fill="url(#hl)")
            + stars(h, 7, 30, 10) + body)
    return svg(W, h, full, style, defs, clip_round(W, h, R, 0), bg=GLACIER[0])


def marquee_slugs():
    """Every category's tile apps, taken in turn, so neighbours are from different shelves."""
    shows = [show.split() for _, _, show in CAT.values()]
    return [row[i] for i in range(max(map(len, shows))) for row in shows if i < len(row)]


def section_title(eyebrow, h2, sub):
    """Centred: a small caps label between two short rules, the heading and one line under it."""
    ew = tw("mono-medium", eyebrow, 12, .14)
    out = (text("mono-medium", eyebrow, 12, W / 2, 56, LINK, "middle", track=.14)
           + rect(W / 2 - ew / 2 - 46, 51, 32, 1.5, 1, LINK, extra=' fill-opacity=".5"')
           + rect(W / 2 + ew / 2 + 14, 51, 32, 1.5, 1, LINK, extra=' fill-opacity=".5"')
           + text("medium", h2, 38, W / 2, 104, INK, "middle", track=-.015)
           + text("regular", sub, 16, W / 2, 136, INK2, "middle"))
    return out


def shimmer(x, y, w, h, rx, k, uid):
    """A soft band of light that sweeps across a card now and then, card by card."""
    return (f'<clipPath id="sc{uid}"><rect x="{num(x)}" y="{num(y)}" width="{num(w)}" height="{num(h)}" rx="{rx}"/></clipPath>'
            f'<g clip-path="url(#sc{uid})"><g class="sh" style="animation-delay:{k * .18:.2f}s">'
            f'<rect x="{num(x - 140)}" y="{num(y - 20)}" width="110" height="{num(h + 40)}" fill="url(#shg)" transform="skewX(-18)"/></g></g>')


SHINE_DEFS = ('<linearGradient id="shg"><stop stop-color="SHINE" stop-opacity="0"/><stop offset=".5" stop-color="SHINE" stop-opacity=".09"/>'
              '<stop offset="1" stop-color="SHINE" stop-opacity="0"/></linearGradient>')


def shine_css(dist):
    return (f".sh{{animation:sh 9s cubic-bezier(.45,0,.25,1) infinite}}"
            f"@keyframes sh{{0%,55%{{transform:translateX(0)}}75%,100%{{transform:translateX({dist}px)}}}}")


def categories_svg(apps, icons_dark):
    by_slug = {a["slug"]: a for a in apps}
    counts = categories(apps)
    cats = [c for c in CAT if c in counts] + [c for c in counts if c not in CAT]
    cats = cats[:9]
    body = section_title("CATEGORIES", "Browse by category",
                         f"{len(apps)} apps on {len(cats)} shelves, from media servers to home automation.")
    cols, gap, th = 3, 14, 150
    cw = (W - 2 * P - (cols - 1) * gap) / cols
    defs, chip_css = "", ""
    top = 176
    for k, c in enumerate(cats):
        x, y = P + (k % cols) * (cw + gap), top + (k // cols) * (th + gap)
        ic, col, show = CAT.get(c, ("blocks", INK2, ""))
        defs += (f'<radialGradient id="g{k}" cx="0" cy="0" r="1" gradientTransform="scale(1.1,1.3)">'
                 f'<stop stop-color="{col}" stop-opacity=".16"/><stop offset="1" stop-color="{col}" stop-opacity="0"/></radialGradient>')
        body += (rect(x + .5, y + .5, cw - 1, th - 1, 16, BG2, LINE) + rect(x + .5, y + .5, cw - 1, th - 1, 16, f"url(#g{k})")
                 + shimmer(x, y, cw, th, 16, k, f"c{k}")
                 + rect(x + 18, y + 18, 40, 40, 10, col, extra=' fill-opacity=".12"') + rect(x + 18.5, y + 18.5, 39, 39, 10, "none", col, ' stroke-opacity=".3"')
                 + icon(ic, x + 28, y + 28, 20, col, 1.7)
                 + text("medium", c, 18, x + 72, y + 36, INK)
                 + "".join(text("regular", line, 13, x + 72, y + 56 + j * 18, INK2)
                           for j, line in enumerate(wrap("regular", CAT_DESC.get(c, ""), 13, cw - 72 - 18, 2))))
        picks = [by_slug[s] for s in show.split() if s in by_slug and icons_dark[s]]
        picks += [a for a in apps if a["category"] == c and icons_dark[a["slug"]] and a not in picks][:5 - len(picks)]
        ix, s = x + 18, 30
        for j, a in enumerate(picks[:5]):
            body += (rect(ix - 2, y + th - 50 - 2, s + 4, s + 4, 9, BG2)
                     + app_icon(a["name"], icons_dark[a["slug"]], ix, y + th - 50, s, f"q{k}{j}", 7))
            ix += s - 4
        # "347 apps", the number rolling up like the footer's
        nstr, rest_ = str(counts[c]), " apps"
        nw, rw_ = tw("semi", nstr, 12.5, 0), tw("semi", rest_, 12.5)
        lw = nw + rw_ + 22
        lx_ = x + cw - 18 - lw
        digits, css = odometer(nstr, 12.5, lx_ + 11 + nw / 2, y + th - 30.5, f"k{k}", "semi", col, 0)
        chip_css += css
        body += (rect(lx_, y + th - 47, lw, 24, 12, col, extra=' fill-opacity=".14"') + digits
                 + text("semi", rest_, 12.5, lx_ + 11 + nw, y + th - 30.5, col))
    rows = math.ceil(len(cats) / cols)
    h = top + rows * (th + gap) - gap + 40
    return svg(W, h, themed(body), shine_css(cw + 300) + chip_css, themed(defs + SHINE_DEFS))


LOVED = ["immich", "jellyfin", "home-assistant", "nextcloud", "vaultwarden", "ollama", "paperless-ngx", "affine"]


def loved_svg(apps, icons):
    """A fixed set of favourites (LOVED), four to a row: just the icon and the name."""
    by_slug = {a["slug"]: a for a in apps}
    picks = [by_slug[s_] for s_ in LOVED if s_ in by_slug and icons.get(s_)]
    if not picks:
        return ""
    body = section_title("PEOPLE LIKE", "Apps people love", "A few favourites to get your home server started.")
    cols, gap, rh = 4, 14, 84
    cw = (W - 2 * P - (cols - 1) * gap) / cols
    top = 176
    for k, a in enumerate(picks):
        x, y = P + (k % cols) * (cw + gap), top + (k // cols) * (rh + gap)
        body += (rect(x + .5, y + .5, cw - 1, rh - 1, rh / 2, BG2, LINE) + shimmer(x, y, cw, rh, rh / 2, k, f"m{k}")
                 + app_icon(a["name"], icons[a["slug"]], x + 16, y + 16, 52, f"m{k}", 26)
                 + text("medium", wrap("medium", a["name"], 17, cw - 96, 1)[0], 17, x + 82, y + 48, INK))
    rows = math.ceil(len(picks) / cols)
    return svg(W, top + rows * (rh + gap) - gap + 44, themed(body), shine_css(cw + 300), themed(SHINE_DEFS))


def features_svg(apps):
    """What makes the store different, as four open quadrants split by a fading cross: no cards."""
    n = len(apps)
    feats = [
        ("users", "#8ab4ff", f"{n} APPS", "The largest community app store",
         "Free, open source apps, each one checked before it ships, with more added every week."),
        ("refresh-cw", "#74d98a", "EVERY DAY", "Always up to date",
         "A daily job finds new upstream versions, rebuilds the apps and updates the store by itself."),
        ("layers", "#b49cff", "YOUR OWN STORE", "Custom bundles",
         "Pick the apps you want and get your own store link that holds only those apps."),
        ("box", "#ffc46b", "ONE CONTAINER", "All-in-one apps",
         "Apps that need a database, cache and workers come packed into one container, ready to run."),
    ]
    body = section_title("WHY ICESTORE", "Made to stay out of your way", "Add it once. The store keeps itself fresh.")
    top, qh, mid = 176, 150, W / 2
    defs = ('<linearGradient id="vx" x2="0" y2="1"><stop stop-color="#a9bdcb" stop-opacity="0"/><stop offset=".5" stop-color="#a9bdcb" stop-opacity=".35"/>'
            '<stop offset="1" stop-color="#a9bdcb" stop-opacity="0"/></linearGradient>'
            '<linearGradient id="hx"><stop stop-color="#a9bdcb" stop-opacity="0"/><stop offset=".5" stop-color="#a9bdcb" stop-opacity=".35"/>'
            '<stop offset="1" stop-color="#a9bdcb" stop-opacity="0"/></linearGradient>')
    body += rect(mid - .5, top, 1, 2 * qh, fill="url(#vx)") + rect(P, top + qh - .5, W - 2 * P, 1, fill="url(#hx)")
    for k, (ic, col, tag, title, desc) in enumerate(feats):
        qx, qy = (P + 10 if k % 2 == 0 else mid + 40), top + (k // 2) * qh + 30
        defs += (f'<radialGradient id="fg{k}"><stop stop-color="{col}" stop-opacity=".32"/>'
                 f'<stop offset="1" stop-color="{col}" stop-opacity="0"/></radialGradient>')
        cx, cy = qx + 34, qy + 40
        # each icon moves in its own way: the people bob, the arrows turn, the layers fan out, the box hops
        cls = {"users": "bob", "refresh-cw": "spin", "layers": "fan", "box": "hop"}[ic]
        art = icon(ic, cx - 16, cy - 16, 32, col, 1.6)
        if ic == "layers":  # one class per layer, so they can spread apart
            parts = iter(("l1", "l2", "l3"))
            art = re.sub(r"<path ", lambda m: f'<path class="{next(parts)}" ', art)
        body += (f'<circle class="glow" style="animation-delay:-{k * .8:.1f}s" cx="{cx}" cy="{cy}" r="44" fill="url(#fg{k})"/>'
                 + f'<g class="{cls}">' + art + "</g>"
                 + text("mono-medium", tag, 12, qx + 94, qy + 18, col, track=.12)
                 + text("medium", title, 22, qx + 94, qy + 46, INK, track=-.01))
        for j, line in enumerate(wrap("regular", desc, 14.5, 330, 2)):
            body += text("regular", line, 14.5, qx + 94, qy + 72 + j * 21, INK2)
    style = (".glow{transform-box:fill-box;transform-origin:center;animation:glow 4.5s ease-in-out infinite}"
             "@keyframes glow{0%,100%{transform:scale(.85);opacity:.7}50%{transform:scale(1.1);opacity:1}}"
             ".spin{transform-box:fill-box;transform-origin:center;animation:spin 9s cubic-bezier(.6,0,.4,1) infinite}"
             "@keyframes spin{0%,70%{transform:rotate(0)}100%{transform:rotate(360deg)}}"
             ".bob{transform-box:fill-box;transform-origin:center bottom;animation:bob 3.2s ease-in-out infinite}"
             "@keyframes bob{0%,60%,100%{transform:none}70%{transform:translateY(-4px) scale(1.06)}80%{transform:none}88%{transform:translateY(-2px)}}"
             ".fan .l1{animation:l1 4s cubic-bezier(.4,0,.2,1) infinite}.fan .l3{animation:l3 4s cubic-bezier(.4,0,.2,1) infinite}"
             "@keyframes l1{0%,30%,85%,100%{transform:none}50%,70%{transform:translateY(-3px)}}"
             "@keyframes l3{0%,30%,85%,100%{transform:none}50%,70%{transform:translateY(3px)}}"
             ".hop{transform-box:fill-box;transform-origin:center bottom;animation:hop 3.6s ease-in-out infinite}"
             "@keyframes hop{0%,55%,100%{transform:none}63%{transform:translateY(-6px) rotate(-6deg)}71%{transform:translateY(0) rotate(4deg)}"
             "78%{transform:rotate(-2deg)}85%{transform:none}}")
    return svg(W, top + 2 * qh + 30, themed(body), style, themed(defs))


def just_added_svg(apps, icons):
    """The six newest apps, by the first commit of their Apps/ folder."""
    new = sorted((a for a in apps if a.get("added")), key=lambda a: -a["added"])[:6]
    if not new:
        return ""
    body = section_title("JUST ADDED", "Fresh in the store", "The six newest apps in the store, redrawn every week.")
    cols, gap, th = 6, 12, 146
    cw = (W - 2 * P - (cols - 1) * gap) / cols
    top = 176
    for k, a in enumerate(new):
        x, y = P + k * (cw + gap), top
        s_ = 56
        body += (rect(x + .5, y + .5, cw - 1, th - 1, 16, BG2, LINE) + shimmer(x, y, cw, th, 16, k, f"n{k}")
                 + app_icon(a["name"], icons[a["slug"]], x + (cw - s_) / 2, y + 20, s_, f"n{k}", 13)
                 + text("medium", wrap("medium", a["name"], 15, cw - 20, 1)[0], 15, x + cw / 2, y + 104, INK, "middle")
                 + text("regular", wrap("regular", a["category"] or "", 12.5, cw - 20, 1)[0], 12.5, x + cw / 2, y + 123, INK2, "middle"))
    return svg(W, top + th + 44, themed(body), shine_css(cw + 300), themed(SHINE_DEFS))


STEP = 2.4  # seconds each platform name stays in the headline


def bundles_svg(bundles, icons, n_total):
    body = section_title("BUNDLES", "Apps that work well together",
                         f"{n_total} ready-made sets, grouped by what you want to run. Here are six of them.")
    cols, gap, bh = 3, 14, 168
    cw = (W - 2 * P - (cols - 1) * gap) / cols
    top = 176
    for k, b in enumerate(bundles):
        x, y = P + (k % cols) * (cw + gap), top + (k // cols) * (bh + gap)
        body += rect(x + .5, y + .5, cw - 1, bh - 1, 14, BG2, LINE) + shimmer(x, y, cw, bh, 14, k + 9, f"b{k}")
        with_icon = [a for a in b["apps"] if icons.get(a["slug"])]
        ix, s = x + 20, 34
        for j, a in enumerate(with_icon[:5]):
            body += (rect(ix - 2, y + 18, s + 4, s + 4, 10, BG2)
                     + app_icon(a["name"], icons[a["slug"]], ix, y + 20, s, f"b{k}{j}", 8))
            ix += s - 3
        more = len(b["apps"]) - min(5, len(with_icon))
        if more > 0:  # the rest as a deck of tile edges, one per app (up to 10), so bigger bundles look bigger
            ex = ix + 6
            for d in range(min(more, 10)):
                body += rect(ex, y + 22 + d * .6, 6, s - 4 - d * 1.2, 2.5, LINK, extra=f' fill-opacity="{.5 - d * .04:.2f}"')
                ex += 5
            body += text("mono", f"+{more}", 12, ex + 8, y + 42, INK3)
        body += text("medium", b["name"], 18, x + 20, y + 84, INK)
        for j, line in enumerate(wrap("regular", b.get("tagline") or "", 13.5, cw - 40, 2)):
            body += text("regular", line, 13.5, x + 20, y + 106 + j * 19, INK2)
        body += text("mono", f'{len(b["apps"])} apps', 11.5, x + 20, y + bh - 18, INK3)
    rows = math.ceil(len(bundles) / cols)
    return svg(W, top + rows * (bh + gap) - gap + 44, themed(body), shine_css(cw + 300), themed(SHINE_DEFS))


def odometer(value, size, cx, base, uid, font="medium", fill="#fff", track=-.02):
    """The number drawn as rolling digit columns that tick up to it every LOOP seconds.
    Without motion the columns rest on the right digits."""
    f, step = font, size * 1.25
    total = tw(f, value, size, track)
    x, out, css = cx - total / 2, "", ""
    for j, ch in enumerate(value):
        w = tw(f, ch, size, track)
        d = int(ch)
        col = "".join(text(f, str(i), size, x + w / 2, base + i * step, fill, "middle") for i in range(d + 1))
        name = f"o{uid}{j}"
        css += (f".{name}{{transform:translateY(-{d * step:.1f}px);animation:{name} {LOOP}s cubic-bezier(.2,.8,.2,1) infinite {j * .12:.2f}s}}"
                f"@keyframes {name}{{0%,4%{{transform:translateY(0)}}22%,100%{{transform:translateY(-{d * step:.1f}px)}}}}")
        out += (f'<clipPath id="{name}c"><rect x="{num(x - 2)}" y="{num(base - size * .8)}" width="{num(w + 4)}" height="{num(size * .94)}"/></clipPath>'
                f'<g clip-path="url(#{name}c)"><g class="{name}">{col}</g></g>')
        x += w + track * size
    return out, css


LOOP = 12  # seconds between two runs of the footer's rolling numbers


def help_svg(cfg, n_apps, n_bundles, n_os):
    h, c = 420, W / 2
    body = (text("mono-medium", "FREE AND OPEN SOURCE", 12, c, 58, TAPE, "middle", track=.14)
            + text("medium", "Missing an app?", 40, c, 108, "#fff", "middle", track=-.015)
            + text("regular", "Ask for it on GitHub. New apps also show up in the RSS feed as they are added.", 16.5, c, 142, SOFT, "middle"))
    # the one action: the whole picture links to a new GitHub issue
    label = "Request an app on GitHub"
    bw = 18 + 18 + 10 + tw("medium", label, 15) + 22
    bx = c - bw / 2
    body += (rect(bx, 168, bw, 46, 23, "#fff", extra=' filter="url(#bs)"') + icon("github", bx + 18, 182, 18, L_INK, 1.8)
             + text("medium", label, 15, bx + 46, 196.5, L_INK))
    # the store in three numbers, on frosted cards
    stats = [(str(n_apps), "apps to install"), (str(n_os), "platforms"), (str(n_bundles), "bundles")]
    cw, gap, cy = 196, 16, 246
    sx = c - (3 * cw + 2 * gap) / 2
    odo_css = ""
    for k, (v, label) in enumerate(stats):
        x = sx + k * (cw + gap)
        digits, css = odometer(v, 32, x + cw / 2, cy + 44, k)
        odo_css += css
        body += (rect(x + .5, cy + .5, cw - 1, 84, 16, "rgba(255,255,255,.07)", "rgba(255,255,255,.16)") + digits
                 + text("regular", label, 13.5, x + cw / 2, cy + 66, SOFT, "middle"))
    body += rect(P, 358, W - 2 * P, 1, fill="rgba(255,255,255,.14)")
    body += text("regular", f'Made by {cfg["author"]} in New Zealand  ·  icestore.app', 13.5, c, 386, SOFT, "middle")
    names = [n for _, n, _ in OSES]
    body += text("regular", f'A community project, not affiliated with {", ".join(names[:-1])} or {names[-1]}.',
                 12, c, 406, "rgba(240,249,255,.55)", "middle")
    full = rect(0, 0, W, h, fill="url(#gc)") + rect(0, 0, W, h, fill="url(#fg)") + stars(h, 11, 40, 6) + body
    style = ".tw{animation:tw 3.2s ease-in-out infinite}@keyframes tw{0%,100%{opacity:.15}50%{opacity:1}}" + odo_css
    defs = (glacier_defs(h) + SHADOW + '<radialGradient id="fg" cx=".5" cy="0" r=".7"><stop stop-color="#fff" stop-opacity=".12"/>'
            '<stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>')
    return svg(W, h, full, style, defs, clip_round(W, h, 0, R), bg=GLACIER[3])


def merge(pieces):
    """Stack the pieces into one SVG: glyphs drawn once, every other id made unique per piece."""
    glyphs, styles, defs, body, y = {}, [], "", "", 0
    for n, piece in enumerate(p for p in pieces if p):
        h = float(re.search(r'height="([\d.]+)"', piece).group(1))
        style, d, inner = re.fullmatch(r'<svg[^>]*><style>(.*?)</style><defs>(.*?)</defs>(.*)</svg>\n?', piece, re.S).groups()
        for m in re.finditer(r'<path id="([a-z-]+\.\d+)" d="[^"]*"/>', d):
            glyphs[m.group(1)] = m.group(0)
        d = re.sub(r'<path id="[a-z-]+\.\d+" d="[^"]*"/>', "", d)
        ids = set(re.findall(r'id="([^"]+)"', d + inner))
        def pre(m, ids=ids, n=n):
            return m.group(1) + (f"p{n}-{m.group(2)}" if m.group(2) in ids else m.group(2)) + m.group(3)
        d, inner = (re.sub(r'(id="|url\(#|href="#)([^")]+)([")])', pre, t) for t in (d, inner))
        for rule in re.findall(r'[^{}]+\{(?:[^{}]|\{[^{}]*\})*\}', style):  # keep each rule once
            if rule not in styles:
                styles.append(rule)
        defs += d
        body += f'<g transform="translate(0,{num(y)})">{inner}</g>'
        y += h
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{num(y)}" viewBox="0 0 {W} {num(y)}">'
            f'<style>{theme_css()}{"".join(styles)}</style><defs>{"".join(glyphs.values())}{defs}</defs>{body}</svg>\n')


# -- README ---------------------------------------------------------------------

def readme_block(apps, bundles, cfg):
    counts = categories(apps)
    alt = (f'{cfg["site_name"]}: {len(apps)} apps for {", ".join(n for _, n, _ in OSES[:-1])} and {OSES[-1][1]}. '
           f'Categories: {", ".join(f"{c} ({n})" for c, n in counts.items())}. '
           f'Bundles: {", ".join(b["name"] for b in bundles[:6])}.')
    return (f'<p align="center"><a href="{e(cfg["base_url"])}"><img src="readme/readme.svg" width="100%" '
            f'alt="{e(alt)}"></a></p>')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--no-readme", action="store_true", help="draw the SVGs only, leave README.md alone")
    args = ap.parse_args()

    cfg = dict(DEFAULTS)
    if (SITE / "site.json").exists():
        cfg.update(json.loads((SITE / "site.json").read_text(encoding="utf-8")))
    cfg["base_url"] = cfg["base_url"].rstrip("/") + "/"

    apps = []
    for folder in sorted(p for p in (ROOT / "Apps").iterdir() if p.is_dir() and not p.name.startswith(".")):
        try:
            apps.append(load_app(folder))
        except Exception as ex:
            sys.exit(f"::error::Apps/{folder.name}: {ex}")
    apps.sort(key=lambda a: a["name"].lower())
    bundles = load_bundles(apps)
    dates = git_dates()  # needs the full history (fetch-depth: 0)
    for a in apps:
        a["added"] = dates.get(a["folder"].name, (0, 0))[0]
    if len({a["added"] for a in apps}) < 7:  # a shallow clone: no real dates, so no "Just added"
        for a in apps:
            a["added"] = 0

    # only the apps that are drawn get their icon embedded, so the pictures stay small
    with_icon = [a for a in apps if a["icon"]]
    want = {a["slug"] for a in apps if a["featured"]} | set(marquee_slugs())
    want |= set(LOVED)
    want |= {a["slug"] for a in sorted((a for a in apps if a["added"]), key=lambda a: -a["added"])[:6]}
    want |= {a["slug"] for b in bundles[:6] for a in [a for a in b["apps"] if a["icon"]][:5]}
    for c in categories(apps):
        want |= {a["slug"] for a in [a for a in with_icon if a["category"] == c][:5]}
    icons = {a["slug"]: picture(a["icon"].read_bytes()) if a["icon"] and a["slug"] in want else "" for a in apps}

    logos = {}
    for i, n, path in OSES:
        try:
            logos[i] = picture((SITE / "static" / path).read_bytes(), 64)
        except Exception as ex:  # a letter tile is fine for a while
            print(f"::warning::{n} logo: {ex}")
            logos[i] = ""

    args.out.mkdir(parents=True, exist_ok=True)
    picture_svg = merge([
        hero(apps, cfg, icons, OSES, logos),
        loved_svg(apps, icons),
        features_svg(apps),
        categories_svg(apps, icons),
        just_added_svg(apps, icons),
        bundles_svg(bundles[:6], icons, len(bundles)),
        help_svg(cfg, len(apps), len(bundles), len(OSES)),
    ])
    for old in ("apps.svg", "marquee.svg", "stores.svg", "hero.svg", "categories.svg", "bundles.svg", "help.svg"):
        (args.out / old).unlink(missing_ok=True)  # left over from when the README was several pictures
    shutil.rmtree(args.out / "apps", ignore_errors=True)
    (args.out / "readme.svg").write_text(picture_svg, encoding="utf-8", newline="\n")

    if not args.no_readme:
        md = README.read_text(encoding="utf-8")
        if START not in md or END not in md:
            sys.exit(f"::error::README.md needs {START} and {END}")
        head, rest = md.split(START, 1)
        md = head + START + "\n" + readme_block(apps, bundles, cfg) + "\n" + END + rest.split(END, 1)[1]
        README.write_text(md, encoding="utf-8", newline="\n")
    print(f"Wrote readme/readme.svg ({len(picture_svg) / 1024:.0f} KB) for {len(apps)} apps")


if __name__ == "__main__":
    main()
