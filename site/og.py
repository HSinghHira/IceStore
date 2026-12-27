"""Link preview (Open Graph) images for the website, drawn with Pillow.

  home_card()  img/og.png, the image for every page without its own: the live app count
               and the icons of the newest apps
  app_card()   app/<slug>/og.jpg, one per app: its icon, name, tagline and category, with
               its first screenshot when it has one

Both are 1200 x 630. build.py calls them; app cards are kept in .cache/site-og/ under a
hash of what they show, so a build only draws new or changed ones.
"""
import io
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
FONTS = HERE / "fonts"
W, H = 1200, 630
PAD = 80
VERSION = "4"            # change it when the design changes, and every cached card is drawn again

INK = (255, 255, 255)
SOFT = (226, 241, 252)    # --cob-soft on the glacier
DIM = (178, 211, 235)
TAPE, TAPE_INK = (201, 233, 255), (6, 49, 77)
FROST = (92, 184, 245)
# the platforms IceStore installs on, in the site's order (logos from static/img/os/; the SVG
# ones are kept as PNG in og-assets/ so a build does not need rsvg-convert)
PLATFORMS = ["zimaos.png", "casaos.png", "recasaos.png", "homeio.webp", "mos.png",
             "portainer.png", "cosmos.png", "dockge.png", "komodo.png", "yacht.png"]

_fonts, _bg, _logos = {}, None, None


def platform_logos():
    global _logos
    if _logos is None:
        _logos = []
        for n in PLATFORMS:
            f = HERE / "og-assets" / n
            f = f if f.exists() else HERE / "static" / "img" / "os" / n
            im = load_icon(f)
            if im is not None:
                _logos.append(im)
    return _logos


def platform_row(im, x, y, size, gap):
    """The platform logos, each on a small white tile, in one row. Returns the row's right edge."""
    x, y = round(x), round(y)
    for logo_im in platform_logos():
        tile = Image.new("RGBA", (size, size), (255, 255, 255, 255))
        src = logo_im.copy()
        inner = round(size * .72)
        src.thumbnail((inner, inner), Image.LANCZOS)
        if max(src.size) < inner:
            k = inner / max(src.size)
            src = src.resize((round(src.width * k), round(src.height * k)), Image.LANCZOS)
        tile.alpha_composite(src, ((size - src.width) // 2, (size - src.height) // 2))
        shadow(im, (x, y, x + size, y + size), size * .26, blur=10, offset=4, alpha=70)
        im.alpha_composite(rounded(tile, (size, size), round(size * .26)), (x, y))
        x += size + gap
    return x - gap


def font(weight, size):
    key = (weight, size)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(str(FONTS / f"IBMPlexSans-{weight}.woff"), size)
    return _fonts[key]


def background():
    """The site's glacier gradient (165deg, #084268 to #2f8fcf) with its faint dot grid. Drawn once."""
    global _bg
    if _bg is None:
        stops = [(0x08, 0x42, 0x68), (0x0c, 0x60, 0x98), (0x2f, 0x8f, 0xcf)]
        # a small gradient along the 165deg axis, scaled up (smooth, and quick)
        sw, sh = 120, 63
        small = Image.new("RGB", (sw, sh))
        px = small.load()
        # 165deg points down and a little to the left: t grows with y and with -x
        dx, dy = -0.2588, 0.9659
        lo = min(dx * x + dy * y for x in (0, sw) for y in (0, sh))
        hi = max(dx * x + dy * y for x in (0, sw) for y in (0, sh))
        for y in range(sh):
            for x in range(sw):
                t = (dx * x + dy * y - lo) / (hi - lo)
                a, b, u = (stops[0], stops[1], t * 2) if t < .5 else (stops[1], stops[2], t * 2 - 1)
                px[x, y] = tuple(round(a[i] + (b[i] - a[i]) * u) for i in range(3))
        _bg = small.resize((W, H), Image.BICUBIC).convert("RGBA")
        dots = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(dots)
        for y in range(12, H, 28):
            for x in range(12, W, 28):
                d.ellipse((x - 1.2, y - 1.2, x + 1.2, y + 1.2), fill=(205, 235, 255, 34))
        _bg.alpha_composite(dots)
    return _bg.copy()


def logo(im, x, y, size=48):
    """The IceStore mark (an outlined tile, three dots and a frost square) and its name."""
    s = size * 4      # drawn large, then scaled down, for smooth edges
    m = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(m)
    w = round(s * .075)
    d.rounded_rectangle((w // 2, w // 2, s - w // 2, s - w // 2), radius=round(s * .24), outline=INK, width=w)
    r, a, b = s * .095, s * .35, s * .65
    for cx, cy in ((a, a), (b, a), (a, b)):
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=INK)
    q = s * .105
    d.rounded_rectangle((b - q, b - q, b + q, b + q), radius=round(s * .05), fill=FROST)
    im.alpha_composite(m.resize((size, size), Image.LANCZOS), (x, y))
    f = font("SemiBold", round(size * .62))
    ImageDraw.Draw(im).text((x + size + 18, y + size / 2), "IceStore", font=f, fill=INK, anchor="lm")


def load_icon(path):
    """An app icon as RGBA, or None. SVGs go through rsvg-convert when it is installed."""
    if not path:
        return None
    try:
        path = Path(path)
        if path.suffix.lower() == ".svg":
            if not shutil.which("rsvg-convert"):
                return None
            png = subprocess.run(["rsvg-convert", "-w", "256", "-h", "256", "--keep-aspect-ratio", str(path)],
                                 capture_output=True, check=True).stdout
            im = Image.open(io.BytesIO(png))
        else:
            im = Image.open(path)
        im.seek(0)
        return im.convert("RGBA")
    except Exception:
        return None


def letter_icon(name, size):
    """A coloured tile with the app's first letter, for apps without an icon (as on the site)."""
    import colorsys
    h = (200 + (sum(ord(c) for c in name) % 40) * 4) % 360
    rgb = tuple(round(v * 255) for v in colorsys.hls_to_rgb(h / 360, .42, .55))
    im = Image.new("RGBA", (size, size), rgb + (255,))
    ImageDraw.Draw(im).text((size / 2, size / 2), (name[:1] or "?").upper(), font=font("SemiBold", round(size * .55)),
                            fill=INK, anchor="mm")
    return im


def shadow(im, box, radius, blur=18, offset=10, alpha=90):
    """A soft drop shadow under box, tinted with the glacier ink rather than grey."""
    x0, y0, x1, y1 = box
    W, H = im.size
    m = Image.new("L", (W // 2, H // 2), 0)    # blurred at half size
    ImageDraw.Draw(m).rounded_rectangle((x0 / 2, (y0 + offset) / 2, x1 / 2, (y1 + offset) / 2),
                                        radius=radius / 2, fill=alpha)
    m = m.filter(ImageFilter.GaussianBlur(blur / 2)).resize((W, H), Image.BILINEAR)
    layer = Image.new("RGBA", (W, H), (2, 24, 40, 0))
    layer.putalpha(m)
    im.alpha_composite(layer)


def rounded(src, size, radius):
    """src cut to a size (w, h) box with rounded corners (antialiased mask)."""
    w, h = size
    mask = Image.new("L", (w * 3, h * 3), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w * 3 - 1, h * 3 - 1), radius=radius * 3, fill=255)
    out = src.convert("RGBA").copy()
    out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", (w, h), 0), mask.resize((w, h), Image.LANCZOS)))
    return out


def full_bleed(icon):
    """True when an icon is a near-square, opaque tile of its own (all four corners inset a little are solid)."""
    w, h = icon.size
    if not (0.92 < w / h < 1.08):
        return False
    a = icon.getchannel("A")
    k = round(min(w, h) * .12)
    return all(a.getpixel(p) > 240 for p in ((k, k), (w - 1 - k, k), (k, h - 1 - k), (w - 1 - k, h - 1 - k)))


def icon_tile(im, icon, name, x, y, size):
    """The app icon on a white rounded tile, the way the site shows icons."""
    radius = round(size * .23)
    shadow(im, (x, y, x + size, y + size), radius, blur=22, offset=12, alpha=110)
    tile = Image.new("RGBA", (size, size), (255, 255, 255, 255))
    if icon is None:
        tile = letter_icon(name, size)
    elif full_bleed(icon):    # an icon that is already a square tile fills the whole tile
        tile = icon.convert("RGBA").resize((size, size), Image.LANCZOS)
    else:
        inner = round(size * .78)
        src = icon.copy()
        src.thumbnail((inner, inner), Image.LANCZOS)
        if src.width < inner and src.height < inner:     # small icons are scaled up too
            k = inner / max(src.width, src.height)
            src = src.resize((max(1, round(src.width * k)), max(1, round(src.height * k))), Image.LANCZOS)
        tile.alpha_composite(src, ((size - src.width) // 2, (size - src.height) // 2))
    im.alpha_composite(rounded(tile, (size, size), radius), (x, y))


def wrap(text, f, width, lines):
    """text broken into at most `lines` lines that fit width; the last one ends in … when cut."""
    out, cur = [], ""
    for w in text.split():
        t = f"{cur} {w}".strip()
        if cur and f.getlength(t) > width:
            out.append(cur)
            cur = w
        else:
            cur = t
    if cur:
        out.append(cur)
    out = [l if f.getlength(l) <= width else _cut(l, f, width) for l in out]
    if len(out) > lines:
        out = out[:lines]
        out[-1] = _cut(out[-1].rstrip(" ,;:.–-"), f, width, always=True)
    return out


def _cut(t, f, width, always=False):
    """t shortened until it and an ellipsis fit width."""
    if not always and f.getlength(t) <= width:
        return t
    while t and f.getlength(t + "…") > width:
        t = t[:-1].rstrip()
    return t.rstrip(" ,;:.–-") + "…"


def pill(im, x, y, text, f, fill, ink, h, pad=16):
    """A rounded label h high; returns its width."""
    d = ImageDraw.Draw(im)
    tw = round(f.getlength(text))
    pad = (pad, 0)
    d.rounded_rectangle((x, y, x + tw + pad[0] * 2 - 1, y + h - 1), radius=h / 2, fill=fill)
    d.text((x + pad[0], y + h / 2), text, font=f, fill=ink, anchor="lm")
    return tw + pad[0] * 2


def screenshot_panel(im, shot, x, y, w, h):
    """The first screenshot in a window frame, running off the right and bottom edges."""
    bar = 34
    radius = 18
    shadow(im, (x, y, x + w, y + h), radius, blur=34, offset=18, alpha=130)
    win = Image.new("RGBA", (w, h), (11, 26, 36, 255))
    d = ImageDraw.Draw(win)
    for i, c in enumerate(((255, 95, 87), (254, 188, 46), (40, 200, 64))):
        cx = 22 + i * 20
        d.ellipse((cx - 6, bar / 2 - 6, cx + 6, bar / 2 + 6), fill=c)
    s = shot.convert("RGB")
    k = w / s.width
    s = s.resize((w, max(1, round(s.height * k))), Image.LANCZOS, reducing_gap=2.0)
    s = s.crop((0, 0, w, min(s.height, h - bar)))
    win.paste(s, (0, bar))
    win = rounded(win, (w, h), radius)
    ImageDraw.Draw(win).rounded_rectangle((0, 0, w - 1, h - 1), radius=radius, outline=(255, 255, 255, 46), width=2)
    im.alpha_composite(win, (x, y))


def app_card(job):
    """Draws one app's card and saves it as JPEG. job: (dest, name, tagline, category, icon path,
    screenshot path or None). Returns dest, or None when it failed."""
    dest, name, tagline, category, icon_path, shot_path = job
    try:
        im = background()
        logo(im, PAD, 64)
        shot = None
        if shot_path:
            try:
                shot = Image.open(shot_path)
                shot.seek(0)
                shot.draft("RGB", (1240, 1240))    # JPEGs decode at a smaller size, much quicker
                shot.load()
            except Exception:
                shot = None
        icon = load_icon(icon_path)
        d = ImageDraw.Draw(im)
        if shot is not None:
            col = 560
            screenshot_panel(im, shot, 690, 150, 620, 560)
            icon_tile(im, icon, name, PAD, 168, 128)
            ty = 334
        else:
            col = 640
            icon_tile(im, icon, name, 830, 155, 290)
            ty = 190
        # the name: as large as fits in two lines
        for size in (72, 64, 56, 48):
            f = font("SemiBold", size)
            lines = wrap(name, f, col, 2)
            if len(lines) == 1 or size == 48:
                break
        lh = round(f.size * 1.12)
        for i, line in enumerate(lines):
            d.text((PAD, ty + i * lh), line, font=f, fill=INK, anchor="lt")
        ty += lh * len(lines) + 18
        by = H - 74
        if tagline:
            f = font("Regular", 29)
            room = max(1, min(4, (by - 40 - ty) // 40))    # as many lines as fit above the category
            for i, line in enumerate(wrap(tagline, f, col, room)):
                d.text((PAD, ty + i * 40), line, font=f, fill=SOFT, anchor="lt")
        # bottom: the category and the platforms it installs on
        # the category label and the logos are the same height, on one line
        row = 36 if shot is not None else 40
        x, top = PAD, by - row // 2
        if category:
            x += pill(im, x, top, category, font("Medium", round(row * .52)), TAPE, TAPE_INK, row) + 14
        platform_row(im, x, top, row, 6 if shot is not None else 8)
        im.convert("RGB").save(dest, "JPEG", quality=80, optimize=True, progressive=True)
        return dest
    except Exception:
        return None


def home_card(dest, count, icons):
    """img/og.png: the live app count, the platform logos and popular apps' icons scattered on the
    right, some faded. icons: [(name, icon path)], most popular first."""
    import random
    im = background()
    # the icons first, so the text sits above any glow
    rnd = random.Random(7)          # the same layout every build
    spots = [  # x, y, size, opacity: a hand-tuned scatter, big and clear in the middle, faded at the edges
        (930, 70, 128, 1), (1080, 230, 112, 1), (900, 330, 140, 1), (1090, 420, 96, .55),
        (830, 190, 70, .35), (820, 440, 84, .3), (980, 520, 76, .35), (1150, 60, 72, .3),
        (800, 30, 64, .25), (1110, 560, 60, .25), (860, 560, 66, .4), (720, 540, 56, .2),
    ]
    loaded = [(n, load_icon(p)) for n, p in icons]
    loaded = [(n, i) for n, i in loaded if i is not None][:len(spots)]
    order = list(range(len(loaded)))
    rnd.shuffle(order)
    for (x, y, size, op), k in zip(spots, order):
        name, icon = loaded[k]
        tilt = rnd.uniform(-9, 9)
        t = Image.new("RGBA", (size + 80, size + 80), (0, 0, 0, 0))
        icon_tile(t, icon, name, 40, 40, size)
        t = t.rotate(tilt, resample=Image.BICUBIC, expand=False)
        if op < 1:
            t.putalpha(t.getchannel("A").point(lambda v, op=op: round(v * op)))
        im.alpha_composite(t, (x - 40, y - 40))
    logo(im, PAD, 72, 50)
    d = ImageDraw.Draw(im)
    f = font("SemiBold", 64)
    d.text((PAD, 182), f"{count} apps for the", font=f, fill=INK, anchor="lt")
    d.text((PAD, 256), "server you run at home", font=f, fill=INK, anchor="lt")
    d.text((PAD, 360), "Free, open source and one link to add", font=font("Regular", 28), fill=SOFT, anchor="lt")
    d.text((PAD, 452), "WORKS WITH", font=font("Medium", 17), fill=DIM, anchor="lt")
    platform_row(im, PAD, 482, 50, 10)
    im.convert("RGB").save(dest, "PNG")
