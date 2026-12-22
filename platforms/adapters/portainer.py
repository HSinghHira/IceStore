"""Portainer App Templates (Settings -> App Templates -> URL).

In the main branch:

    stores/portainer/templates.json                     {"version": "3", "templates": [...]}
    stores/portainer/stacks/<app>/docker-compose.yml    each app's compose file

Every app is a type 3 (Compose stack) template. Portainer's "Deploy the
stack" button always deploys from git: it sends `repository.url` and
`repository.stackfile` and clones the repo's default branch, depth 1
(app/react/portainer/templates/app-templates/DeployFormWidget/StackDeployForm
and api/git/service.go). So `repository` points at this repo and the stack
file under stores/portainer/stacks/. The same file is also inline in
`stackFile`, which Portainer uses for its preview. Host folders, the time
zone, the user ids and the server IP are the template's `env` entries:
Portainer shows them in the deploy form and passes them to the stack, so
`${APPDATA}` etc. in the compose file get the values people type in.
"""
import html
import json
import re

from . import stack
from .base import Adapter


class Portainer(Adapter):
    name = "portainer"
    prefix = "portainer"

    def build_app(self, app, out, result):
        ov = self.enabled(app, result)
        c, env = stack.build(self, app, ov)
        body = stack.header(app, self.name) + stack.dump_yaml(c)
        d = out / "stacks" / app.slug
        d.mkdir(parents=True, exist_ok=True)
        (d / "docker-compose.yml").write_text(body, encoding="utf-8", newline="\n")
        page = app.site_page(self.store["site"])
        note = (f"{html.escape(self.words(app.tagline, app))} "
                f'Full details, settings and the first sign-in: <a href="{page}" target="_blank">{page}</a>')
        if app.port:
            note += f"<br>Opens on port <b>{app.port}</b>."
        t = {
            "type": 3,
            "title": app.title,
            "name": app.slug,
            "description": self.words(app.tagline, app),
            "note": note,
            "logo": app.icon,
            "categories": [self.category(app)],
            "platform": "linux",
            "repository": {"url": self.store["repo"],
                           "stackfile": f"stores/{self.prefix}/stacks/{app.slug}/docker-compose.yml"},
            "stackFile": body,
            "env": [{"name": k, "label": stack.label(k), "default": v, "description": stack.hint(k)}
                    for k, v in env.items()],
        }
        if not t["env"]:
            del t["env"]
        t.update(ov.get("template") or {})
        result.data = t
        result.path, result.port, result.format = d, app.port, "stack"
        if "arm64" not in app.architectures:
            result.warnings.append("amd64 only")

    def build_store(self, apps, results, out):
        templates = []
        for app in apps:
            r = results[app.slug]
            if r.status == "ok":
                templates.append({"id": len(templates) + 1, **r.data})
        p = out / "templates.json"
        p.write_text(json.dumps({"version": "3", "templates": templates}, indent=1, ensure_ascii=False) + "\n",
                     encoding="utf-8", newline="\n")

    def check(self, out, results):
        data = json.loads((out / "templates.json").read_text(encoding="utf-8"))
        by_name = {t["name"]: t for t in data["templates"]}
        for slug, r in results.items():
            if r.status != "ok":
                continue
            t = by_name.get(slug)
            if not t:
                r.errors.append("missing from templates.json")
                continue
            for k in ("title", "description", "stackFile"):
                if not t.get(k):
                    r.errors.append(f"template has no {k}")
            if not (out / "stacks" / slug / "docker-compose.yml").is_file():
                r.errors.append("the stack file the template names is missing")
            stack.check_body(t["stackFile"] + json.dumps(t.get("env", [])), r, data_ok=True)
            if re.search(r"(?<![\w.-])/DATA\b", t["stackFile"]):   # /DATA only as an env default
                r.errors.append("compose file still has /DATA")
