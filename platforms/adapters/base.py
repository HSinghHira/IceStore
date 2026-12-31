"""What every adapter shares: the result type, skipping, and text clean-up."""
import re
from dataclasses import dataclass, field
from pathlib import Path

from model import fmt, map_paths, sub_var, walk

# A ZimaOS top-level data folder in a path, like /DATA/Gallery (AppData is mapped per app).
DATA_FOLDER = re.compile(r"/DATA/(?!AppData\b)([A-Za-z0-9_-]+)")
# The same folder as a whole path segment, spaces and all ("/DATA/3D Models"). Only used on
# volume sources, where the segment's end is known; prose has no such end.
DATA_SEGMENT = re.compile(r"^/DATA/(?!AppData(?:/|$))([^/:]+)")


def path_var(src):
    """Host folder -> the variable that holds it in a stack: /DATA/AppData/$AppID -> APPDATA,
    /DATA/Media -> MEDIA_PATH, /DATA -> DATA_PATH, /DATA/3D Models -> FOLDER_3D_MODELS_PATH.
    Always a valid compose variable name (letters, digits, _; no leading digit)."""
    if src.endswith("$AppID"):
        return "APPDATA"
    name = re.sub(r"[^A-Z0-9]+", "_", src.rstrip("/").rsplit("/", 1)[-1].upper()).strip("_") or "DATA"
    return ("FOLDER_" if name[0].isdigit() else "") + name + "_PATH"


def volume_sources(compose):
    """Every host path a service mounts (long and short volume syntax)."""
    for svc in (compose.get("services") or {}).values():
        for v in svc.get("volumes") or []:
            if isinstance(v, dict):
                if v.get("source"):
                    yield str(v["source"])
            elif isinstance(v, str):
                yield v.split(":", 1)[0]


def spaced_folders(compose):
    """Top-level /DATA folders with a space in the name, like "3D Models". DATA_FOLDER stops at
    the space, so these are mapped as a whole, or a stack would get "${3D_PATH} Models"."""
    out = set()
    for src in volume_sources(compose):
        m = DATA_SEGMENT.match(src)
        if m and " " in m.group(1).strip():
            out.add(m.group(1).strip())
    return sorted(out)


def spaced_lower(folder):
    """"3D Models" -> "3d Models": only the first word is lower-cased, which is what these
    folders got before they were mapped whole, so form-based platforms keep the same default."""
    first, _, rest = folder.partition(" ")
    return first.lower() + " " + rest


class Skip(Exception):
    """Raise from build_app when an app cannot run on this platform. The message is the reason."""


@dataclass
class AppResult:
    slug: str
    status: str = "ok"            # ok | skipped | error
    reason: str = ""
    warnings: list = field(default_factory=list)
    errors: list = field(default_factory=list)
    port: object = None           # the port the app opens on, for the report
    format: str = ""              # adapter-specific layout note, for the report
    path: Path = None             # the main file or folder written for the app
    data: object = None           # an entry build_store puts in a store-wide index file


class Adapter:
    name = ""
    native = False                # True: the platform reads Apps/ itself, nothing to write
    # Where --write-repo puts the output: None = the repo root, through owned()/outputs()
    # (MOS), "x" = the folder stores/x/ (replaced as a whole).
    prefix = None

    def __init__(self, cfg, store):
        self.cfg = cfg or {}
        self.store = store or {}

    # ---- the three steps the generator calls
    def build_app(self, app, out: Path, result: AppResult):
        """Write one app into out/. Raise Skip to leave it out."""
        raise NotImplementedError

    def build_store(self, apps, results, out: Path):
        """Write the store-level files (index, README, maintainer file)."""

    def check(self, out: Path, results):
        """Look over the written files; add to result.errors / result.warnings."""

    # ---- where the output lives in the IceStore repo (--write-repo)
    def owned(self, root: Path):
        """Paths in the repo root this adapter generated last time (deleted before writing)."""
        return []

    def outputs(self, out: Path):
        """Paths in out/ to copy to the repo root, at the same relative place."""
        return []

    # ---- helpers adapters use
    def enabled(self, app, result):
        ov = app.override(self.name)
        if ov.get("enabled") is False:
            raise Skip(ov.get("reason") or f"turned off in platforms/{self.name}/overrides/{app.slug}.yml")
        return ov

    def translate(self, obj, app, keep_vars=(), path_map=None, placeholders=None):
        """Master compose strings -> this platform: host paths, CasaOS variables, IP placeholders."""
        path_map = {k: fmt(v, app) for k, v in (path_map or self.path_map_for(app)).items()}
        vars_ = {k: fmt(v, app) for k, v in (self.cfg.get("vars") or {}).items() if k not in keep_vars}
        holders = placeholders or self.cfg.get("placeholders") or {}

        literal = re.compile(r"/DATA/AppData/" + re.escape(app.slug) + r"(?=/|$|[\s:\"'])")

        def fn(s):
            s = literal.sub("/DATA/AppData/$AppID", s)   # paths in start-up messages name the app outright
            s = map_paths(s, path_map)
            for k, v in vars_.items():
                s = sub_var(s, k, v)
            for k, v in holders.items():
                s = s.replace(k, v)
            return s
        return walk(obj, fn)

    def path_map_for(self, app):
        """path_map plus every other /DATA/<Folder> the app uses, mapped with path_fallback,
        so a ZimaOS folder missing from config.yml cannot leave /DATA/ in the output."""
        pm = dict(self.cfg.get("path_map") or {})
        fallback = self.cfg.get("path_fallback")
        if fallback:
            for folder in spaced_folders(app.compose):
                if not any(k == f"/DATA/{folder}" or k.startswith(f"/DATA/{folder}/") for k in pm):
                    pm[f"/DATA/{folder}"] = fallback.replace("{folder}", spaced_lower(folder)).replace("{Folder}", folder)
            for folder in sorted(set(DATA_FOLDER.findall(str(app.compose)))):
                if any(f.startswith(folder + " ") for f in spaced_folders(app.compose)) \
                        and not re.search(r"/DATA/" + re.escape(folder) + r"(?![ \w-])", str(app.compose)):
                    continue   # only seen as the start of a spaced folder, mapped above
                if not any(k == f"/DATA/{folder}" or k.startswith(f"/DATA/{folder}/") for k in pm):
                    pm[f"/DATA/{folder}"] = fallback.replace("{folder}", folder.lower()).replace("{Folder}", folder)
        return pm

    def words(self, s, app, **extra):
        """App Store copy (description, notes) with platform wording."""
        for a, b in self.cfg.get("text_replace") or []:
            s = s.replace(fmt(a, app, **extra), fmt(b, app, **extra))
        own = (self.cfg.get("path_map") or {}).get("/DATA/AppData/$AppID")
        if own:   # "/DATA/AppData/ntfy/password.txt" -> "<this platform's app folder>/password.txt"
            s = re.sub(r"/DATA/AppData/" + re.escape(app.slug) + r"\b", lambda _m: fmt(own, app), s)
        fallback = self.cfg.get("path_fallback")
        if fallback:
            for folder in spaced_folders(app.compose):   # before DATA_FOLDER cuts them at the space
                s = s.replace(f"/DATA/{folder}", fallback.replace("{folder}", spaced_lower(folder))
                              .replace("{Folder}", folder))
            s = DATA_FOLDER.sub(lambda m: fallback.replace("{folder}", m.group(1).lower())
                                .replace("{Folder}", m.group(1)), s)
        root = (self.cfg.get("path_map") or {}).get("/DATA")
        if root:   # the whole storage, as in "your files (/DATA)"
            s = re.sub(r"(?<![\w.-])/DATA\b(?!/)", root, s)
        return s

    def category(self, app):
        return (self.cfg.get("categories") or {}).get(app.category) or app.category
