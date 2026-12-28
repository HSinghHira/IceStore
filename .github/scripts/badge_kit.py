#!/usr/bin/env python3
"""Drawing helpers for the app badges (app_badges.py): text as outlines (Inter, Unbounded and
JetBrains Mono), embedded icons and plain SVG shapes. These are the helpers the README pictures
used before readme_svgs.py moved to the site's newer look; the badges keep this look.
"""
import base64
import functools
import html
import io
import os
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "site"))
from build import HERE as SITE, ICONS, hue  # noqa: E402

CACHE = Path(os.environ.get("ICESTORE_CACHE", Path.home() / ".cache" / "icestore-readme"))
FONTS_REV = "e7db6ca603fd4862010383ff17ffd6cc4ffac1c0"  # google/fonts commit, so the outlines never change by surprise
FONTS = {  # name: (file in google/fonts/ofl, axis values); the site uses Unbounded 800 and Inter 400-700
    "display": ("unbounded/Unbounded[wght].ttf", {"wght": 800}),
    "regular": ("inter/Inter[opsz,wght].ttf", {"wght": 400, "opsz": 14}),
    "medium": ("inter/Inter[opsz,wght].ttf", {"wght": 500, "opsz": 32}),
    "semi": ("inter/Inter[opsz,wght].ttf", {"wght": 600, "opsz": 14}),
    "mono": ("jetbrainsmono/JetBrainsMono[wght].ttf", {"wght": 500}),
    "mono-bold": ("jetbrainsmono/JetBrainsMono[wght].ttf", {"wght": 700}),
}

# colours from site/static/css/style.css
CARD, LINE, MUT, DIM = "rgba(255,255,255,.035)", "rgba(255,255,255,.09)", "rgba(255,255,255,.58)", "rgba(255,255,255,.35)"
AC, AC2, INK = "#4cc9f0", "#a5e8ff", "#031219"

W = 1000           # every piece is a slice of a page this wide
P, G = 30, 20      # side padding and gap between cards
R = 28             # corner radius of the whole picture
COLS = 4           # app cards per row
CARD_H = 96        # app card height
CARD_W = (W - 2 * P - (COLS - 1) * G) / COLS
STYLE = "@media(prefers-reduced-motion:reduce){*{animation:none!important}}"


def e(s):
    return html.escape(str(s))


def num(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


def fetch(url):
    if not url.startswith(("http://", "https://")):  # a logo the site serves from site/static/
        return (SITE / "static" / url).read_bytes()
    req = urllib.request.Request(url, headers={"User-Agent": "IceStore-readme-svgs"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


# -- text as outlines ---------------------------------------------------------

class Face:
    def __init__(self, name):
        file, axes = FONTS[name]
        static = CACHE / f"{name}-{FONTS_REV[:7]}.ttf"
        if not static.exists():
            CACHE.mkdir(parents=True, exist_ok=True)
            src = CACHE / f"{FONTS_REV[:7]}-{Path(file).name}"
            if not src.exists():
                src.write_bytes(fetch(f"https://cdn.jsdelivr.net/gh/google/fonts@{FONTS_REV}/ofl/{urllib.parse.quote(file)}"))
            instancer.instantiateVariableFont(TTFont(src), axes).save(static)
        f = TTFont(static)
        self.cmap, self.glyphs, self.hmtx = f.getBestCmap(), f.getGlyphSet(), f["hmtx"]
        upm = f["head"].unitsPerEm
        self.upm, self.cap = upm, (getattr(f["OS/2"], "sCapHeight", 0) or upm * .7) / upm
        self.asc, self.desc = f["hhea"].ascent / upm, -f["hhea"].descent / upm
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


def text(font, s, size, x, y, fill="#fff", anchor="start", track=0):
    """Each glyph is drawn once in the picture's <defs> (see svg()) and placed here with <use>."""
    f = face(font)
    x -= {"start": 0, "middle": .5, "end": 1}[anchor] * f.width(s, size, track)
    k, adv, uses = size / f.upm, 0, ""
    for c in s:
        g = f.gid(c)
        if f.glyph(g):
            uses += f'<use href="#{font}.{f.order[g]}" x="{adv:.0f}"/>'
        adv += f.hmtx[g][0] + track * f.upm
    return f'<g fill="{fill}" transform="translate({num(x)},{num(y)}) scale({k:.5f},{-k:.5f})">{uses}</g>'


def glyph_defs(markup):
    """<path> for every glyph the picture places."""
    return "".join(f'<path id="{n}.{i}" d="{face(n).glyph(face(n).names[int(i)])}"/>'
                   for n, i in dict.fromkeys(re.findall(r'href="#([a-z-]+)\.(\d+)"', markup)))


def fit(font, s, size, max_w):
    """Shrink the size until the text fits."""
    return min(size, size * max_w / face(font).width(s, size))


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


def icon(n, x, y, size, color):
    """One of the site's line icons (build.ICONS, 24x24, stroke 2)."""
    return (f'<g transform="translate({num(x)},{num(y)}) scale({size / 24:.4f})" fill="none" stroke="{color}" '
            f'stroke-width="2" stroke-linecap="round" stroke-linejoin="round">{ICONS[n]}</g>')


def clip_round(w, h, rx_top, rx_bottom):
    """Path of a w x h box with its own corner radii (for rounding the picture's outer corners)."""
    t, b = rx_top, rx_bottom
    return (f'M0,{t} A{t},{t} 0 0 1 {t},0 H{num(w - t)} A{t},{t} 0 0 1 {num(w)},{t} V{num(h - b)} '
            f'A{b},{b} 0 0 1 {num(w - b)},{num(h)} H{b} A{b},{b} 0 0 1 0,{num(h - b)} Z')


def picture(data, px=128):
    """Square-cropped WebP data URI on the site's icon backdrop (#0d1317)."""
    im = Image.open(io.BytesIO(data)).convert("RGBA")
    s = min(im.size)
    l, t = (im.width - s) // 2, (im.height - s) // 2
    im = im.crop((l, t, l + s, t + s)).resize((px, px), Image.LANCZOS)
    bg = Image.new("RGBA", im.size, (13, 19, 23, 255))
    bg.alpha_composite(im)
    buf = io.BytesIO()
    bg.convert("RGB").save(buf, "WEBP", quality=85, method=6)
    return "data:image/webp;base64," + base64.b64encode(buf.getvalue()).decode()


def app_icon(name, uri, x, y, s, uid):
    """The icon, or the site's letter tile in the app's colour when there is none."""
    clip = f'<clipPath id="c{uid}"><rect x="{num(x)}" y="{num(y)}" width="{s}" height="{s}" rx="12"/></clipPath>'
    if uri:
        return (f'{clip}<image href="{uri}" x="{num(x)}" y="{num(y)}" width="{s}" height="{s}" '
                f'clip-path="url(#c{uid})"/>')
    h = hue(name)
    return (f'<linearGradient id="p{uid}" x2="1" y2="1"><stop stop-color="hsl({188 + h * .5:.1f},85%,44%)"/>'
            f'<stop offset="1" stop-color="hsl({212 + h * .4:.1f},80%,34%)"/></linearGradient>'
            + rect(x, y, s, s, 12, f"url(#p{uid})")
            + text("semi", name[:1].upper(), s * .42, x + s / 2, y + s / 2 + s * .42 * .36, anchor="middle"))


def svg(w, h, body, style="", defs="", clip=None, bg="#000"):
    """A slice of the page: black background (or bg), optional rounded outline, own <style>."""
    inner = rect(0, 0, w, h, fill=bg) + body
    defs = glyph_defs(defs + body) + defs
    if clip:
        defs += f'<clipPath id="pg"><path d="{clip}"/></clipPath>'
        inner = f'<g clip-path="url(#pg)">{inner}</g>'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{num(w)}" height="{num(h)}" viewBox="0 0 {num(w)} {num(h)}">'
            f'<style>{style}{STYLE}</style><defs>{defs}</defs>{inner}</svg>\n')
