"""Runtipi app store (Settings -> App Stores -> Add App Store).

Runtipi clones a git repo and reads `apps/<id>/` from its root. The store URL
may name a branch as .../tree/<branch> (runtipi packages/backend/src/modules/
app-stores/repos.helpers.ts, getRepoBaseUrlAndBranch; cloned with depth 1),
so IceStore's store is the `platforms` branch:

    https://github.com/HSinghHira/IceStore/tree/platforms

    apps/<id>/config.json             app info (packages/common/src/schemas/app-info.ts)
    apps/<id>/docker-compose.yml      Compose with x-runtipi, schema_version 2 ("dynamic compose")
    apps/<id>/metadata/description.md
    apps/<id>/metadata/logo.jpg

Runtipi adds its own network, Traefik labels and the `${APP_PORT}:<internal
port>` mapping (docker/builders/compose.builder.ts), so the main web port is
taken out of `ports` and becomes `x-runtipi.internal_port`; config.json's
`port` is the same host port as on ZimaOS. `network_mode: bridge` is dropped
too, because Runtipi leaves any service with a network_mode off its network.
App data goes to ${APP_DATA_DIR}/data, shared folders under
${ROOT_FOLDER_HOST}/media/data, as in Runtipi's own store.
"""
import datetime as dt
import json

from PIL import Image

from model import deep_merge, dump_yaml, parse_port

from . import stack
from .base import Adapter, Skip

CATEGORIES = {"network", "media", "development", "automation", "social", "utilities", "photography",
              "security", "featured", "books", "data", "music", "finance", "gaming", "ai"}


def stamp(day):
    """'2026-12-09' -> milliseconds at noon UTC that day (Runtipi wants a time in the past)."""
    d = dt.datetime.strptime(str(day)[:10], "%Y-%m-%d").replace(hour=12, tzinfo=dt.timezone.utc)
    now = dt.datetime.now(dt.timezone.utc)
    return int(min(d, now - dt.timedelta(minutes=1)).timestamp() * 1000)


class Runtipi(Adapter):
    name = "runtipi"
    prefix = ""          # apps/ must sit at the root of the branch

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        if any(s.get("build") for s in app.services().values()):
            raise Skip("builds its image locally")
        c = self.translate(app.compose, app)
        stack.strip_casaos(c)
        c.pop("name", None)            # Runtipi names the project itself
        main = c["services"][app.main]
        internal = None
        host_mode = main.get("network_mode") == "host"
        for svc in c["services"].values():
            if svc.get("network_mode") == "bridge":
                svc.pop("network_mode")
        if app.port and not host_mode:
            keep = []
            for p in main.get("ports") or []:
                pp = parse_port(p)
                if pp["published"] == app.port and pp["protocol"] == "tcp" and internal is None:
                    internal = pp["target"]
                else:
                    keep.append(p)
            if keep:
                main["ports"] = keep
            else:
                main.pop("ports", None)
        xr = {"is_main": True}
        if internal:
            xr["internal_port"] = int(internal) if str(internal).isdigit() else internal
        main["x-runtipi"] = xr
        c["x-runtipi"] = {"schema_version": 2}
        deep_merge(c, ov.get("compose"))
        if host_mode:
            result.warnings.append("host network: Runtipi cannot put it behind its proxy")

        d = out / "apps" / app.slug
        (d / "metadata").mkdir(parents=True, exist_ok=True)
        (d / "docker-compose.yml").write_text(stack.header(app, self.name) + dump_yaml(c),
                                              encoding="utf-8", newline="\n")
        cat = self.category(app)
        updated = stamp(app.meta.get("update_at") or "2026-01-01")
        info = {
            "name": app.title,
            "id": app.slug,
            "available": True,
            "exposable": not host_mode and bool(internal),
            "dynamic_config": True,
            "port": int(app.port) if app.port.isdigit() else None,
            "no_gui": not app.port,
            "https": app.scheme == "https",
            # Runtipi offers an update when this number grows; the day the app was last updated always does.
            "tipi_version": int(str(app.meta.get("update_at") or "2026-01-01")[:10].replace("-", "")),
            "version": app.version or "latest",
            "categories": [cat] if cat in CATEGORIES else ["utilities"],
            "short_desc": self.words(app.tagline, app),
            "description": self.words(app.tagline, app),
            "author": app.developer or app.author or "IceStore",
            "source": app.repo or app.website or self.store["repo"],
            "website": app.site_page(self.store["site"]),
            "supported_architectures": [a for a in app.architectures if a in ("amd64", "arm64")] or ["amd64"],
            "form_fields": [],
            "created_at": updated,
            "updated_at": updated,
            "min_tipi_version": "4.0.0",
        }
        if info["port"] is None:
            del info["port"]
        if app.path not in ("", "/"):
            info["url_suffix"] = app.path.strip("/")
        info.update(ov.get("template") or {})
        (d / "config.json").write_text(json.dumps(info, indent=2, ensure_ascii=False) + "\n",
                                       encoding="utf-8", newline="\n")
        (d / "metadata" / "description.md").write_text(self.description_md(app), encoding="utf-8", newline="\n")
        icon = app.dir / "icon.png"
        if icon.exists():
            im = Image.open(icon).convert("RGBA")
            bg = Image.new("RGBA", im.size, (255, 255, 255, 255))
            bg.alpha_composite(im)
            side = max(im.size)
            sq = Image.new("RGB", (side, side), (255, 255, 255))
            sq.paste(bg.convert("RGB"), ((side - im.width) // 2, (side - im.height) // 2))
            sq.resize((256, 256), Image.LANCZOS).save(d / "metadata" / "logo.jpg", quality=88)
        else:
            result.warnings.append("no icon.png, Runtipi shows its default logo")
        result.path, result.port, result.format = d, app.port, "dynamic compose"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def description_md(self, app):
        body = self.words(app.description, app)
        # The master starts with a "Visit: <site page>" line; say it once, at the top, in Runtipi's words.
        lines = [ln for ln in body.splitlines() if not ln.startswith("Visit: [")]
        page = app.site_page(self.store["site"])
        return (f"# {app.title}\n\n{self.words(app.tagline, app)}\n\n"
                f"Full details, settings and the first sign-in: [{page}]({page})\n\n"
                + "\n".join(lines).strip() + "\n")

    def check(self, out, results):
        import yaml
        for r in results.values():
            if r.status != "ok":
                continue
            raw = (r.path / "docker-compose.yml").read_text(encoding="utf-8")
            c = yaml.safe_load(raw)
            mains = [n for n, s in c["services"].items() if (s.get("x-runtipi") or {}).get("is_main")]
            if len(mains) != 1:
                r.errors.append(f"{len(mains)} services marked is_main")
            for n, s in c["services"].items():
                if not s.get("image"):
                    r.errors.append(f"service {n} has no image")
            info = json.loads((r.path / "config.json").read_text(encoding="utf-8"))
            for k in ("name", "id", "short_desc", "author", "source", "tipi_version"):
                if info.get(k) in (None, ""):
                    r.errors.append(f"config.json has no {k}")
            if info["id"] != r.path.name:
                r.errors.append("config.json id is not the folder name")
            stack.check_body(raw, r)
