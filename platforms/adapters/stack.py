"""The plain Docker Compose stack most platforms run: the master compose with
x-casaos taken out and every host folder, the time zone, the user ids and the
server IP moved into variables, so people change them in one place.

Used by Dockge, Komodo and Portainer. (MOS has its own copy in mos.py, with
the MOS folder names.) Each platform's defaults come from its block in
platforms/config.yml: path_map, path_fallback, vars and placeholders.
"""
import re

from model import deep_merge, dump_yaml


def path_var(src):
    """/DATA/AppData/$AppID -> APPDATA, /DATA/Media -> MEDIA_PATH, /DATA -> DATA_PATH."""
    return "APPDATA" if src.endswith("$AppID") else src.rstrip("/").rsplit("/", 1)[-1].upper() + "_PATH"


def strip_casaos(c):
    """Drop the ZimaOS-only parts of a compose file: x-casaos blocks and the icon label."""
    c.pop("x-casaos", None)
    for svc in (c.get("services") or {}).values():
        svc.pop("x-casaos", None)
        labels = svc.get("labels")
        if isinstance(labels, dict):
            labels.pop("icon", None)
        elif isinstance(labels, list):
            svc["labels"] = [x for x in labels if not str(x).startswith("icon=")]
        if not svc.get("labels"):
            svc.pop("labels", None)
    return c


def build(adapter, app, ov):
    """-> (compose dict, {VAR: default}) with only the variables the compose file uses, in order."""
    cfg = adapter.cfg
    env, pm = {}, {}
    for src, dst in adapter.path_map_for(app).items():
        var = path_var(src)
        pm[src] = "${" + var + "}"
        env[var] = dst.replace("{slug}", app.slug)
    holders = {k: "${SERVER_IP}" for k in cfg.get("placeholders") or {}}
    env["SERVER_IP"] = next(iter((cfg.get("placeholders") or {}).values()), "YOUR-SERVER-IP")
    c = adapter.translate(app.compose, app, keep_vars=("TZ", "PUID", "PGID"), path_map=pm, placeholders=holders)
    strip_casaos(c)
    deep_merge(c, ov.get("compose"))

    defaults = {k: str(v).replace("{slug}", app.slug) for k, v in (cfg.get("vars") or {}).items()
                if k in ("TZ", "PUID", "PGID")}
    env = {**defaults, **env, **(ov.get("env") or {})}
    body = dump_yaml(c)
    used = {k: env[k] for k in env if re.search(r"(?<!\$)\$\{?" + k + r"\b", body)}
    return c, used


def env_file(app, platform, env):
    lines = [f"# {app.title} for {platform}. Change these before you deploy.", ""]
    return "\n".join(lines + [f"{k}={v}" for k, v in env.items()]) + "\n"


def header(app, platform_name):
    return (f"# Generated from Apps/{app.slug}/docker-compose.yml by platforms/generate.py.\n"
            f"# Do not edit here; change the master file or platforms/{platform_name}/overrides/{app.slug}.yml.\n")


# What each variable is for, shown beside it where the platform has room (Portainer's form).
LABELS = {
    "APPDATA": "App data folder",
    "TZ": "Time zone",
    "PUID": "User id",
    "PGID": "Group id",
    "SERVER_IP": "Server IP address",
}
HINTS = {
    "APPDATA": "Where the app keeps its data on this server.",
    "TZ": "Your time zone, like Europe/London or America/New_York.",
    "PUID": "The user id that owns the app's files.",
    "PGID": "The group id that owns the app's files.",
    "SERVER_IP": "This server's IP address on your network, like 192.168.1.50.",
}


def label(var):
    if var in LABELS:
        return LABELS[var]
    return var.removesuffix("_PATH").replace("_", " ").title() + " folder"


def hint(var):
    return HINTS.get(var) or f"A shared folder on this server ({var.removesuffix('_PATH').lower()})."


def check_body(body, r, data_ok=False):
    """Errors every generated stack shares: ZimaOS names that must never reach another platform.
    data_ok: the platform uses /DATA folders on purpose (Portainer's defaults)."""
    for bad in ("$AppID", "${AppID}", "[ZIMAOS-IP-ADDRESS]", "x-casaos"):
        if bad in body:
            r.errors.append(f"output still has {bad}")
    if not data_ok and re.search(r"(?<![\w.-])/DATA\b", body):
        r.errors.append("output still has /DATA")


__all__ = ["build", "env_file", "header", "label", "hint", "check_body", "strip_casaos", "dump_yaml"]
