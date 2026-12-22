"""Cosmos Cloud market (azukaar/Cosmos-Server; Market -> Sources -> Add).

On the `platforms` branch:

    cosmos/index.json                          {"source", "showcase", "all": [app, ...]}
    cosmos/servapps/<app>/cosmos-compose.json  the install template

index.json has the fields Cosmos reads (src/market/update.go, appDefinition)
and the layout of the official market (azukaar/cosmos-servapps-official,
index.js). Each app's `compose` is a raw.githubusercontent.com address,
which the Cosmos web UI fetches straight from the browser (it allows that).

cosmos-compose.json is Cosmos's own JSON, not Docker Compose: Cosmos creates
the containers itself through the Docker API (src/docker/api_blueprint.go,
ContainerCreateRequestContainer). So:
- Everything is written out in full: no ${VAR} (Cosmos does not interpolate
  like Compose), and `$$` becomes `$`.
- The file is run through the whiskers template engine before it is parsed,
  which replaces every {name}, so each literal {name} is written as \\{name}
  (whiskers drops the backslash).
- `command` and `entrypoint` are split on spaces (strings.Fields), so an app
  whose command has an argument with a space in it is left out.
- One service only: the template names the container {ServiceName}, which
  people pick at install; a second service could not find the first by name.
- App data goes to {DefaultDataPath}/{ServiceName} (/cosmos-storage/<name>),
  the official market's habit. The web port is published as on ZimaOS and
  Cosmos also offers a reverse-proxy route to it.
"""
import json
import re

from model import env_list, parse_port, parse_volume, walk

from .base import Adapter, Skip

# Keys of a Cosmos service (api_blueprint.go). Anything else is listed in the report.
SIMPLE = ("hostname", "user", "working_dir", "stop_signal", "domainname", "mac_address")
LISTS = ("cap_add", "cap_drop", "security_opt", "dns", "dns_search")
IGNORED = {"x-casaos", "deploy", "stop_grace_period", "healthcheck", "labels", "environment", "ports",
           "volumes", "image", "container_name", "restart", "network_mode", "privileged", "devices",
           "extra_hosts", "command", "entrypoint", "sysctls", "tmpfs", *SIMPLE, *LISTS}
# A whiskers tag (whiskers 0.4 lib/whiskers.js): {name}, {>name}, {for a in b}, {if a}, {if not a}, {/if}.
TAG = re.compile(r"\{(?=(?:[\w.\-@]+|>[\w.\-@]+|for +[\w\-@]+ +in +[\w.\-@]+|if +(?:not +)?[\w.\-@]+|/(?:for|if))\})")
OURS = ("{ServiceName}", "{DefaultDataPath}")


def seconds(v):
    m = re.fullmatch(r"\s*(\d+(?:\.\d+)?)\s*(ms|s|m|h)?\s*", str(v))
    if not m:
        return None
    n, unit = float(m.group(1)), m.group(2) or "s"
    return max(1, int(n * {"ms": 0.001, "s": 1, "m": 60, "h": 3600}[unit]))


def words_cmd(v):
    """Compose command/entrypoint -> the space-separated string Cosmos splits again, or None."""
    parts = v if isinstance(v, list) else str(v).split()
    parts = [str(p) for p in parts]
    if any(not p or re.search(r"\s", p) for p in parts):
        return None
    return " ".join(parts)


def escape_tags(text):
    """Keep every literal {name} in the template away from whiskers, except Cosmos's own variables."""
    keep = {t: f"\0{i}\0" for i, t in enumerate(OURS)}
    for t, k in keep.items():
        text = text.replace(t, k)
    text = TAG.sub(r"\\{", text)
    for t, k in keep.items():
        text = text.replace(k, t)
    return text


class Cosmos(Adapter):
    name = "cosmos"
    prefix = "cosmos"

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        svcs = app.services()
        if len(svcs) != 1:
            raise Skip(f"{len(svcs)} services; a Cosmos template here holds one container")
        svc = self.translate(svcs[app.main], app)
        svc = walk(svc, lambda s: s.replace("$$", "$"))
        if svc.get("networks"):
            raise Skip("needs a custom network")
        left = [m for m in re.findall(r"(?<!\$)\$\{?[A-Za-z_]\w*", json.dumps(svc.get("environment")))]
        for m in left:
            result.warnings.append(f"still refers to a variable: {m}")

        s = {"image": svc["image"], "container_name": "{ServiceName}",
             "restart": svc.get("restart") or "unless-stopped"}
        mode = svc.get("network_mode") or "bridge"
        if mode == "host":
            s["network_mode"] = "host"
        elif mode != "bridge":
            raise Skip(f"network_mode {mode}")
        env = [f"{k}={v}" for k, v in env_list(svc.get("environment"))]
        if env:
            s["environment"] = env
        labels = svc.get("labels") or {}
        if isinstance(labels, list):
            labels = dict(str(x).partition("=")[::2] for x in labels)
        labels = {k: str(v) for k, v in labels.items() if k != "icon"}
        labels["cosmos-icon"] = app.icon
        s["labels"] = labels

        ports, web = [], None
        for p in svc.get("ports") or []:
            pp = parse_port(p)
            ports.append(f"{pp['published'] + ':' if pp['published'] else ''}{pp['target']}/{pp['protocol']}")
            if pp["published"] == app.port:
                web = pp["target"]
        if ports and mode != "host":
            s["ports"] = ports

        vols = []
        data = self.cfg["path_map"]["/DATA/AppData/$AppID"]
        # The container side stays as in the master (a /DATA:/DATA mount keeps /DATA inside).
        targets = [parse_volume(v)["target"] for v in svcs[app.main].get("volumes") or []]
        for v, target in zip(svc.get("volumes") or [], targets):
            vv = {**parse_volume(v), "target": target}
            src = vv["source"] if vv["type"] == "bind" else data + "/" + (vv["source"] or "data")
            m = {"Type": "bind", "Source": src, "Target": vv["target"]}
            if vv["read_only"]:
                m["ReadOnly"] = True
            vols.append(m)
        tmpfs = svc.get("tmpfs") or []
        for t in [tmpfs] if isinstance(tmpfs, str) else tmpfs:
            vols.append({"Type": "tmpfs", "Target": str(t).split(":")[0]})
        if vols:
            s["volumes"] = vols

        if svc.get("privileged"):
            s["privileged"] = True
        if svc.get("devices"):
            s["devices"] = [str(d) for d in svc["devices"]]
        hosts = svc.get("extra_hosts") or []
        if isinstance(hosts, dict):
            hosts = [f"{k}:{v}" for k, v in hosts.items()]
        if hosts:
            s["extra_hosts"] = [str(h).replace("=", ":") for h in hosts]
        for key in ("command", "entrypoint"):
            if svc.get(key):
                w = words_cmd(svc[key])
                if w is None:
                    raise Skip(f"its {key} has an argument with a space, which Cosmos would split")
                s[key] = w
        for key in SIMPLE:
            if svc.get(key):
                s[key] = str(svc[key])
        for key in LISTS:
            if svc.get(key):
                s[key] = [str(x) for x in svc[key]]
        if svc.get("sysctls"):
            sc = svc["sysctls"]
            s["sysctls"] = {str(k): str(v) for k, v in sc.items()} if isinstance(sc, dict) else \
                dict(str(x).split("=", 1) for x in sc)
        if svc.get("stop_grace_period") and seconds(svc["stop_grace_period"]):
            s["stop_grace_period"] = seconds(svc["stop_grace_period"])
        lim = (((svc.get("deploy") or {}).get("resources") or {}).get("limits") or {})
        if lim.get("memory"):
            s["mem_limit"] = str(lim["memory"])
        if lim.get("cpus"):
            s["cpus"] = float(lim["cpus"])
        hc = svc.get("healthcheck") or {}
        test = hc.get("test")
        if test and not hc.get("disable") and test != ["NONE"]:
            s["healthcheck"] = {"test": test if isinstance(test, list) else ["CMD-SHELL", str(test)]}
            for k in ("interval", "timeout", "start_period"):
                if hc.get(k) and seconds(hc[k]):
                    s["healthcheck"][k] = seconds(hc[k])
            if hc.get("retries"):
                s["healthcheck"]["retries"] = int(hc["retries"])
        if web and mode != "host":
            s["routes"] = [{"name": "{ServiceName}", "description": "Expose {ServiceName} to the web",
                            "useHost": True, "target": f"{app.scheme}://{{ServiceName}}:{web}",
                            "mode": "SERVAPP"}]
        lost = sorted(set(svc) - IGNORED)
        if svc.get("read_only"):
            lost.append("read_only")
        if lost:
            result.warnings.append("not carried into the Cosmos template: " + ", ".join(sorted(set(lost))))

        page = app.site_page(self.store["site"])
        where = f"port {app.port}" if app.port else "its port"
        template = {
            "cosmos-installer": {
                "post-install": [{"type": "info", "name": "icestore",
                                  "label": f"{app.title} opens on {where} and keeps its data in "
                                           f"{data}. Full details and the first sign-in: {page}"}],
            },
            "minVersion": "0.20.0",      # mem_limit / cpus (CREATING_A_MARKET_TEMPLATE.md, section 5)
            "services": {"{ServiceName}": s},
        }
        if ov.get("template"):
            template.update(ov["template"])
        d = out / "servapps" / app.slug
        d.mkdir(parents=True, exist_ok=True)
        text = escape_tags(json.dumps(template, indent=2, ensure_ascii=False))
        (d / "cosmos-compose.json").write_text(text + "\n", encoding="utf-8", newline="\n")

        raw = self.store["branch_raw"].rstrip("/") + f"/{self.prefix}/servapps/{app.slug}"
        result.data = {
            "id": app.slug,
            "name": app.title,
            "description": self.words(app.tagline, app),
            "longDescription": "<p>" + self.words(app.tagline, app).replace("&", "&amp;").replace("<", "&lt;")
                               + f'</p><p>Full details: <a href="{page}">{page}</a></p>',
            "tags": [self.category(app), "IceStore"],
            "repository": app.repo or app.website,
            "image": svc["image"],
            "supported_architectures": app.architectures or ["amd64"],
            "icon": app.icon,
            "screenshots": app.screenshots,
            "artefacts": {},
            "compose": f"{raw}/cosmos-compose.json",
        }
        result.path, result.port, result.format = d / "cosmos-compose.json", app.port, "servapp"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def build_store(self, apps, results, out):
        allapps = [results[a.slug].data for a in apps if results[a.slug].status == "ok"]
        featured = {a.slug for a in apps if a.readme.get("featured")}
        index = {"source": self.store["branch_raw"].rstrip("/") + f"/{self.prefix}/index.json",
                 "showcase": [x for x in allapps if x["id"] in featured][:6],
                 "all": allapps}
        (out / "index.json").write_text(json.dumps(index, indent=1, ensure_ascii=False) + "\n",
                                        encoding="utf-8", newline="\n")

    def check(self, out, results):
        for r in results.values():
            if r.status != "ok":
                continue
            text = r.path.read_text(encoding="utf-8")
            for m in re.finditer(r"(?<!\\)\{", text):
                if TAG.match(text, m.start()) and not text.startswith(OURS, m.start()):
                    r.errors.append("a {name} that whiskers would replace is left unescaped")
                    break
            # What Cosmos does before parsing: whiskers drops the escaping backslash, fills in its variables.
            rendered = re.sub(r"\\(\{)", r"\1", text).replace("{ServiceName}", "app") \
                .replace("{DefaultDataPath}", "/cosmos-storage")
            try:
                t = json.loads(rendered)
            except json.JSONDecodeError as e:
                r.errors.append(f"template is not JSON after rendering: {e}")
                continue
            if not t.get("services"):
                r.errors.append("template has no services")
            for bad in ("$AppID", "[ZIMAOS-IP-ADDRESS]"):
                if bad in text:
                    r.errors.append(f"output still has {bad}")
            for svc in t["services"].values():   # host side only; a container path may be /DATA on purpose
                for v in svc.get("volumes") or []:
                    v.pop("Target", None)
            if re.search(r"(?<![\w.-])/DATA\b", json.dumps(t)):
                r.errors.append("output still has /DATA")
