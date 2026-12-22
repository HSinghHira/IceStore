"""Yacht (SelfhostedPro/Yacht) templates (Templates -> New Template -> URL).

One file in the main branch:

    stores/yacht/templates.json            a JSON list of container templates

Yacht templates are single containers in the Portainer v1/v2 shape, read by
backend/api/db/crud/templates.py: `title` and `platform` are required, ports
are "host:container/proto" strings (here as {label: port} pairs, which Yacht
also reads), volumes {container, bind}, env {name, label, default}. Yacht's
template variables (!config, !media, !downloads, !data, !PUID, !PGID) stand
in for the ZimaOS folders and ids, so they follow each user's own settings.

Yacht has no place for a second service, an entrypoint, privileged mode or
a custom network, so apps that need one are left out (and listed in the
report). Settings the form cannot hold (health check, user, limits Yacht
lacks) are listed as warnings.
"""
import json
import math
import re
import shlex

from model import env_list, parse_port, parse_volume, walk

from .base import Adapter, Skip

# Compose keys a Yacht template carries, and the ones it can live without.
CARRIED = {"image", "container_name", "restart", "network_mode", "environment", "ports", "volumes",
           "labels", "x-casaos", "devices", "cap_add", "sysctls", "command", "deploy"}
HARMLESS = {"stop_grace_period", "healthcheck", "init", "logging", "hostname"}


class Yacht(Adapter):
    name = "yacht"
    prefix = "yacht"

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        svcs = app.services()
        if len(svcs) != 1:
            raise Skip(f"{len(svcs)} services; Yacht templates hold one container")
        svc = self.translate(svcs[app.main], app)
        svc = walk(svc, lambda s: s.replace("$$", "$"))
        for key, why in (("entrypoint", "an entrypoint"), ("privileged", "privileged mode"),
                         ("networks", "a custom network")):
            if svc.get(key):
                raise Skip(f"needs {why}, which Yacht templates cannot set")
        mode = svc.get("network_mode") or "bridge"
        if mode not in ("bridge", "host"):
            raise Skip(f"network_mode {mode}")
        lost = sorted(set(svc) - CARRIED - HARMLESS)
        if lost:
            result.warnings.append("not carried into the Yacht template: " + ", ".join(lost))

        ports = []
        for p in svc.get("ports") or []:
            pp = parse_port(p)
            port = f"{pp['published'] + ':' if pp['published'] else ''}{pp['target']}/{pp['protocol']}"
            ports.append({("Web UI" if pp["published"] == app.port else f"Port {pp['target']}"): port})
        volumes = []
        # The container side stays as in the master (a /DATA:/DATA mount keeps /DATA inside).
        targets = [parse_volume(v)["target"] for v in svcs[app.main].get("volumes") or []]
        for v, target in zip(svc.get("volumes") or [], targets):
            vv = {**parse_volume(v), "target": target}
            bind = vv["source"] if vv["type"] == "bind" else \
                fmt_path(self.cfg["path_map"]["/DATA/AppData/$AppID"], app) + "/" + (vv["source"] or "data")
            volumes.append({"container": vv["target"], "bind": bind})
        env = [{"name": k, "label": k, "default": v,
                "description": self.words(app.described(app.main, "envs", k), app) or None}
               for k, v in env_list(svc.get("environment"))]
        devices = []
        for d in svc.get("devices") or []:
            parts = str(d).split(":")
            devices.append({"host": parts[0], "container": parts[1] if len(parts) > 1 else parts[0]})
        labels = svc.get("labels") or {}
        if isinstance(labels, list):
            labels = dict(str(x).partition("=")[::2] for x in labels)
        labels = [{"label": k, "value": str(v)} for k, v in labels.items() if k != "icon"]
        page = app.site_page(self.store["site"])

        t = {
            "type": 1,
            "title": app.title,
            "name": app.slug,
            "description": self.words(app.tagline, app),
            "note": f"Full details, settings and the first sign-in: {page}",
            "categories": [self.category(app)],
            "platform": "linux",
            "logo": app.icon,
            "image": svc["image"],
            "restart_policy": svc.get("restart") or "unless-stopped",
            "ports": ports,
            "volumes": volumes,
            "env": env,
        }
        if mode == "host":
            t["network_mode"] = "host"
            t.pop("ports")
        for key, val in (("devices", devices), ("labels", labels), ("cap_add", svc.get("cap_add") or [])):
            if val:
                t[key] = val
        if svc.get("sysctls"):
            s = svc["sysctls"]
            t["sysctls"] = [{k: str(v)} for k, v in s.items()] if isinstance(s, dict) else \
                [dict([str(x).split("=", 1)]) for x in s]
        if svc.get("command"):   # Yacht's deploy form takes a list of arguments
            cmd = svc["command"]
            t["command"] = [str(x) for x in cmd] if isinstance(cmd, list) else shlex.split(str(cmd))
        lim = (((svc.get("deploy") or {}).get("resources") or {}).get("limits") or {})
        if lim.get("cpus"):
            # Yacht's schema takes whole CPUs only (a fraction breaks the template list): round up.
            t["cpus"] = max(1, math.ceil(float(lim["cpus"])))
        if lim.get("memory"):
            t["mem_limit"] = str(lim["memory"]).lower()
        t.update(ov.get("template") or {})
        result.data, result.port, result.format = t, app.port, "container"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def build_store(self, apps, results, out):
        templates = [results[a.slug].data for a in apps if results[a.slug].status == "ok"]
        p = out / "templates.json"
        p.write_text(json.dumps(templates, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        for r in results.values():
            r.path = p

    def check(self, out, results):
        port_re = re.compile(r"^(?:(?:\d{1,5}:)?\d{1,5}|:\d{1,5})/(?:tcp|udp)$", re.I)  # Yacht's own check
        by_name = {t["name"]: t for t in json.loads((out / "templates.json").read_text(encoding="utf-8"))}
        for slug, r in results.items():
            if r.status != "ok":
                continue
            t = by_name[slug]
            for p in t.get("ports", []):
                for v in p.values():
                    if not port_re.match(v):
                        r.errors.append(f"port Yacht would refuse: {v}")
            # Host side only: a container path may be /DATA on purpose (kept from the master).
            body = json.dumps({k: v for k, v in t.items() if k != "volumes"}) + \
                json.dumps([v["bind"] for v in t.get("volumes", [])])
            for bad in ("$AppID", "[ZIMAOS-IP-ADDRESS]"):
                if bad in body:
                    r.errors.append(f"output still has {bad}")
            if re.search(r"(?<![\w.-])/DATA\b", body):
                r.errors.append("output still has /DATA")


def fmt_path(p, app):
    return p.replace("{slug}", app.slug)
