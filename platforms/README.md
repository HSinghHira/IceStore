# Platforms: one source, more app stores

`Apps/` is the only place an app is written. Other platforms get their store
generated from it, so a compose file is never copied by hand.

| Platform | Reads | Made by |
|---|---|---|
| ZimaOS, CasaOS, ReCasaOS, Homeio | `store.json` / `store.zip` on GitHub Pages | `release-store.yml`, straight from `Apps/` (unchanged) |
| MOS | `maintainer.json`, `compose/<Name>/`, `docker/<Name>.json` in the repo root | `adapters/mos.py` |
| Portainer | `stores/portainer/templates.json` (App Templates URL) + `stores/portainer/stacks/<app>/` | `adapters/portainer.py` |
| Cosmos Cloud | `stores/cosmos/index.json` + `stores/cosmos/servapps/<app>/cosmos-compose.json` (Market source) | `adapters/cosmos.py` |
| Dockge | `stores/dockge/<app>/compose.yaml` + `.env`, copied into the stacks folder | `adapters/dockge.py` |
| Komodo | `stores/komodo/<app>.toml`, a Resource Sync with the compose file inside | `adapters/komodo.py` |
| Yacht | `stores/yacht/templates.json` (Templates URL) | `adapters/yacht.py` |

The last five live in **`stores/`** in `main`, read from
`https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/...`.
`stores/README.md` (written by `generate.py`) tells people how to add each
one. `store.zip` leaves `stores/` out, and a change only there does not
rebuild the website. Runtipi is not supported: it needs an `apps/` folder at
the repo root, which clashes with `Apps/` on Windows and macOS (one folder
there), and IceWhale's store builder needs `Apps/` exactly.

Everything else lives in this one repo. MOS Hub `git clone`s the repo's default
branch and reads those paths from its root (checked in its source, mos-api
`hub.service.js`). It reads only `*.json` files directly inside `docker/`, so
the templates sit beside IceStore's `docker/<app>/` build folders and never touch
them. The ZimaOS/CasaOS builder reads only `Apps/`, and `store.zip` leaves the
MOS files out.

**Never edit the generated files** (`compose/`, `docker/*.json`,
`maintainer.json`). Every run replaces them.

To add the store in MOS, open **Settings → System Configuration → MOS Hub
Settings**, add `https://github.com/HSinghHira/IceStore` and click **Refresh**.
App data goes to `/mnt/cache/appdata/<app>`. Users with a pool not named
`cache` change the path in the install dialog (forms) or in `.env` (stacks).

## Run it

```sh
just platforms                        # make every store and update it in the repo (MOS root + stores/)
just platforms-preview --app ntfy     # one app, into _platforms/ only
```

`just deploy` runs `just platforms` before it commits, so the templates go up
with the app change. The `platforms.yml` workflow does the same on GitHub and
commits anything that was missed (edits made on github.com, merged pull
requests). It needs no secret.

`_platforms/report.md` lists every app that was skipped or has warnings, and
why. `--check` exits 1 on any error. `--compose-config` also runs `docker compose
config` on every generated stack (CI does both).

## What the MOS adapter does

Rules come from the MOS docs (*Creating Your Own MOS Hub Repository*) and the
MOS source (mos-api `hub.service.js`, `dockercompose.service.js`).

- **`docker/<Name>.json`, the MOS install form.** Used for a single-service
  app whose settings all fit the form. Paths, ports and variables become form
  fields, and the rest becomes `docker run` flags (`extra_parameters`): restart,
  init, stop timeout, memory/CPU limits, user, capabilities, read-only, tmpfs,
  hostname, extra hosts and the health check. `$$` in the compose file becomes `$`.
- **`compose/<Name>/` (`compose.yaml`, `.env`, `template.json`), a stack.**
  Used for anything the form cannot hold: several services, an entrypoint
  script, a command, custom networks. `compose.yaml` is the master compose
  minus `x-casaos` and the icon label. Host folders, `TZ`, `PUID`/`PGID` and the
  server IP become `.env` settings, which MOS shows before deploying.
- `/DATA/AppData/$AppID` → `/mnt/cache/appdata/<app>`, `$TZ` → `Etc/UTC`,
  `$PUID`/`$PGID` → `500` (the MOS defaults), `[ZIMAOS-IP-ADDRESS]` → `YOUR-SERVER-IP`.
- `x-casaos.architectures` becomes `architecture`, so MOS hides amd64-only apps
  on ARM machines.
- Anything the form cannot carry is listed in the report ("not carried into the
  MOS form: ..."), never dropped silently. The usual one is
  `deploy.resources.reservations.cpus`, which `docker run` has no flag for. If
  a dropped setting matters, force the app to a stack with `format: compose`.

Store-wide values (path maps, variable values, wording, category names) are in
`config.yml`.

## What the other adapters do

Each was checked against the platform's own source, named in the adapter's
docstring. In short:

- **Portainer**: one type 3 (Compose stack) template per app. Its "Deploy the
  stack" button always deploys from git, so `repository` names this repo and
  `stores/portainer/stacks/<app>/docker-compose.yml` (Portainer clones the
  default branch, depth 1, on each deploy); the file is also inline in
  `stackFile` for the preview. Host folders, `TZ`,
  `PUID`/`PGID` and the server IP are the template's `env` fields (shown in
  the deploy form). App data: `/DATA/AppData/<app>`, the ZimaOS folders
  themselves (ZimaOS and CasaOS keep the system drive read-only; elsewhere
  Docker creates /DATA).
- **Cosmos Cloud**: Cosmos's own JSON template, every value written out
  (Cosmos creates the containers itself, without Compose). Literal `{name}`
  text is escaped for its whiskers templating. One service only, and no
  command with a spaced argument (Cosmos splits on spaces). App data:
  `{DefaultDataPath}/{ServiceName}`.
- **Dockge** and **Komodo**: the same plain stack as MOS's `compose/`, with
  host folders in `.env` (Dockge) or in the TOML's `environment` (Komodo).
  App data: `./data` beside the stack.
- **Yacht**: single-container templates with Yacht's own variables
  (`!config/<app>`, `!media`, `!PUID`). Yacht cannot set privileged mode,
  an entrypoint or a second container, so those apps are left out (see the
  report).

## Per-app overrides: `platforms/<platform>/overrides/<app>.yml`

Optional, and only for what has to differ on one platform (`mos`,
`portainer`, `cosmos`, `dockge`, `komodo`, `yacht`). `Apps/` stays
untouched and no app has one yet. `enabled`, `reason` and `template` work
everywhere; `compose` and `env` on the stack platforms (MOS stacks, Dockge,
Komodo, Portainer). The example is for MOS. A file for an app that does not exist stops the generator,
so a typo or a renamed app is caught.

```yaml
enabled: false                 # leave the app out of MOS
reason: needs a USB device     # shown in the report
format: compose                # or docker; by default it is picked per app
name: My-App                   # template name (default: the title, dashed)
template:                      # merged into docker/<Name>.json or template.json (null deletes a key)
  category: [Media]
compose:                       # merged into compose.yaml (stacks only)
  services:
    myapp:
      privileged: null
env:                           # extra or changed .env lines (stacks only)
  APPDATA: /mnt/user/appdata/myapp
```

## Adding a platform later

1. Read the platform's packaging docs, and its source if the docs don't say
   where it reads the store from. Do not assume it runs the same compose file.
2. Check that its files can share this repo's root without clashing (Umbrel
   cannot: it needs one folder per app at the root).
3. Write `adapters/<name>.py`: a class based on `Adapter` with `build_app`
   (one app → files; raise `Skip("why")` when it cannot run there),
   `build_store` (store-level files), `check` (look over what was written), and
   `owned` / `outputs` (which repo-root paths are its own). `self.translate()`
   and `self.words()` already handle paths, variables and wording.
4. Add it to `ADAPTERS` in `adapters/__init__.py` and give it a block in
   `config.yml`. If it reads `stores/`, set `prefix` (its folder there) and
   add it to `stores_readme()` in `generate.py`. If it reads the
   main branch's root instead (like MOS), add its root paths to the `git add`
   line in `platforms.yml` and the `-x` list in `release-store.yml`.
