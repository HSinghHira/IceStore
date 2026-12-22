"""Dockge (louislam/dockge).

Dockge has no app store. It shows every folder in its stacks directory
(/opt/stacks by default) that holds a compose.yaml, and reads the .env beside
it. So the store is one ready-made stack folder per app:

    stores/dockge/<app>/compose.yaml
    stores/dockge/<app>/.env

in the main branch. People copy a folder into /opt/stacks (or paste
the two files into Dockge's "+ Compose" editor) and press Deploy. Host folders
default to ./data inside the stack folder, which Dockge keeps with the stack.
"""
from . import stack
from .base import Adapter


class Dockge(Adapter):
    name = "dockge"
    prefix = "dockge"

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        c, env = stack.build(self, app, ov)
        d = out / app.slug
        d.mkdir(parents=True, exist_ok=True)
        (d / "compose.yaml").write_text(stack.header(app, self.name) + stack.dump_yaml(c),
                                        encoding="utf-8", newline="\n")
        (d / ".env").write_text(stack.env_file(app, "Dockge", env), encoding="utf-8", newline="\n")
        result.path, result.port, result.format = d, app.port, "stack"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def check(self, out, results):
        for r in results.values():
            if r.status == "ok":
                stack.check_body((r.path / "compose.yaml").read_text(encoding="utf-8")
                                 + (r.path / ".env").read_text(encoding="utf-8"), r)
