"""Komodo (moghtech/komodo).

Komodo has no app store either. It creates resources from TOML ("Resource
Sync"), and a Stack can carry its compose file and .env inside the TOML
(`file_contents`, `environment`, from StackConfig in komodo_client). So each
app is one self-contained file in the main branch:

    stores/komodo/<app>.toml

People add it as a Resource Sync (Git repo mode: repo HSinghHira/IceStore,
branch `main`, resource path `stores/komodo/<app>.toml`), or paste it into a
UI-defined sync, set `server` to their Komodo server's name and execute the
sync. Host folders default to ./data in the stack's run directory.
"""
import tomllib

from . import stack
from .base import Adapter


def toml_str(s):
    """A TOML string: a multi-line literal when it can be one, else an escaped basic string."""
    s = str(s)
    if "\n" in s and "'''" not in s and not s.endswith("'"):
        return "'''\n" + s + "'''"
    out = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t")
    return '"' + "".join(ch if ch >= " " or ch in "\\" else f"\\u{ord(ch):04x}" for ch in out) + '"'


class Komodo(Adapter):
    name = "komodo"
    prefix = "komodo"

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        c, env = stack.build(self, app, ov)
        body = stack.header(app, self.name) + stack.dump_yaml(c)
        env_text = "".join(f"{k}={v}\n" for k, v in env.items())
        server = self.cfg.get("server", "")
        lines = [
            f"# {app.title} from IceStore ({app.site_page(self.store['site'])}).",
            f"# Generated from Apps/{app.slug}/ by platforms/generate.py. Do not edit here.",
            "# Set `server` to the name of the Komodo server that should run it.",
            "",
            "[[stack]]",
            f"name = {toml_str(app.slug)}",
            f"description = {toml_str(self.words(app.tagline, app))}",

            "",
            "[stack.config]",
            f"server = {toml_str(server)}",
        ]
        if app.port:
            path = app.path if app.path.startswith("/") else "/" + app.path
            lines.append(f"links = [{toml_str(f'{app.scheme}://YOUR-SERVER-IP:{app.port}{path}')}]")
        lines += [f"file_contents = {toml_str(body)}"]
        if env_text:
            lines += [f"environment = {toml_str(env_text)}"]
        (out / f"{app.slug}.toml").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
        result.path, result.port, result.format = out / f"{app.slug}.toml", app.port, "stack"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def check(self, out, results):
        for r in results.values():
            if r.status != "ok":
                continue
            raw = r.path.read_text(encoding="utf-8")
            try:
                data = tomllib.loads(raw)
            except tomllib.TOMLDecodeError as e:
                r.errors.append(f"TOML does not parse: {e}")
                continue
            st = (data.get("stack") or [{}])[0]
            if not (st.get("config") or {}).get("file_contents"):
                r.errors.append("stack has no file_contents")
            stack.check_body(raw, r)
