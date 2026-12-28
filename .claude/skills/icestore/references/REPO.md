# REPO.md — the IceStore repo

```
.github/workflows/
  build-<app>.yml        one per all-in-one or wrapper app: builds docker/<app>/ and pushes ghcr.io/hsinghhira/<app>
  release-store.yml      builds the store and the website on pushes to main that touch the store; runs validate.yml alongside; publishes the cdn branch (.github/CDN.md)
  validate.yml           the IceStore checker, the one place it runs: on pull requests and before every store publish
  update-upstream.yml    daily: bumps the FROM tags of every AIO app (then starts its build) and the
                         compose image: tags of tracked third-party apps
.github/scripts/
  check_changed.py       runs check_app.py + `docker compose config` on changed apps (--since REV, --all, --keep-going)
  update_upstream.py     the bumper that update-upstream.yml runs (dry run without --write)
  track_app.py           `just track <app>` / `just track-all`: writes docker/<app>/VERSION for a third-party app
Apps/<app>/
  docker-compose.yml     the store manifest (x-casaos)
  README.md              the app page's Introduction tab (+ front matter)
  icon.png               app icon (store and site)
  screenshot-1.png ...   screenshots for the site slider, in number order
docker/<app>/            all-in-one and wrapper apps: the image's build context
  all-in-one: Dockerfile  aio-init.sh  run-svc.sh  supervisord.conf  nginx.conf.tpl  .gitignore
  shared by all-in-one apps, docker/_common/: capture-meta.sh  lib.sh  credentials.sh (AIO.md 3.8)
  wrapper:    Dockerfile (one FROM, the upstream image)  icestore-init.sh
  tracked:    VERSION only (third-party app, upstream image in the compose; no build)
site/
  build.py  requirements.txt  site.json  static/  templates/
  roadmap.json           planned apps for /roadmap/ (icons in static/img/roadmap/); every Apps/ app is shown after them, faded, as "Live" (SKILL.md 6c)
store-config.json        store id com.icestore, name, maintainer, url
supported-languages.json ["en_US"] — write every x-casaos text as en_US only
justfile                 `just deploy ["message"]` (alias `just d`) = MOS templates, git add -A, commit, push (no checker:
                         GitHub Actions runs it). `just check` / `just check-all` = optional local checker runs.
                         `just track <app>` / `just track-all` = let the bumper keep third-party apps current
.gitattributes           forces LF line endings on shell, Dockerfile, nginx and compose files
README.md                title, the generated README picture, store links and how to ask for an app
readme/readme.svg        the one README picture, drawn by .github/scripts/readme_svgs.py
```

The root `README.md` has no hand-written app table any more. Everything
between `<!-- README-SVGS:START -->` and `<!-- README-SVGS:END -->` is written
by `.github/scripts/readme_svgs.py`: one linked picture, `readme/readme.svg`
(hero with the app count, apps people love, features, categories, just added,
bundles and the footer), and its alt text. Never edit that block by hand.

You don't run it. `update-readme-svgs.yml` runs it on every push to `main` that
touches `Apps/**` (so also when a PR is merged), weekly and on demand, and
commits "Update README pictures" itself. App commits and PRs never include
`README.md` or `readme/`. To preview locally only (don't commit the output):

```bash
pip install -r site/requirements.txt pillow fonttools
python .github/scripts/readme_svgs.py --out /tmp/readme --no-readme
```

"no ports found" warnings are normal for host-network apps.

There is no port ledger file: `scripts/ports.py` reads the ports from the
compose files.

## release-store.yml

Runs on every push to `main` except one that changes only files outside the
store and the website (`paths-ignore`: `docker/`, `platforms/`, `compose/`,
`.claude/`, `tools/`, `readme/`, the per-app build workflows, ...). Start it
by hand with `gh workflow run release-store.yml` if one of those must go out now.

1. `build_appstore.py` from `IceWhaleTech/build-appstore-action` (pinned commit),
   run through `.github/scripts/build_store_cached.py`, over the whole repo →
   `dist/store.json`. The wrapper keeps the screenshots' WebP conversions in
   `.cache/webp` (actions/cache), so only new or changed screenshots are encoded,
   and looks up images missing from the image cache 12 at a time before the
   script's own one-app-at-a-time loop. Both caches persist (no weekly reset);
   entries no app uses are dropped after each successful build.
   Fails the run if an app has no `x-casaos.id`.
2. `zip -r dist/store.zip .` minus `.git`, `.github`, `.claude`, `.history`,
   `dist`, `_site`, `site`, `docker` and `justfile`, so only the store files ship.
   A new top-level folder that isn't part of the store must be added to that
   exclude list too.
3. `python site/build.py --out dist --no-clean` adds the website to the same folder.
4. Deploys `dist/` to GitHub Pages. Base URL comes from `site/site.json`
   (`https://icestore.app/`).
5. Builds the store a second time for the `cdn` branch, with
   `--base-url https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn`, and the
   `publish-cdn` job (the only one with `contents: write`) replaces the
   `cdn` branch with it, purges jsDelivr and checks what it serves. That is
   the Cloudflare-free store address,
   `https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/store.json`.
   Never edit `cdn` by hand. `.github/CDN.md` has the details.

`site/build.py` stops the whole release (exit 1) if any app folder has no
`docker-compose.yml`, no services, or a main service without `image:`. Missing
README, icon or screenshots are only warnings.

## build-<app>.yml

Runs when `docker/<app>/**`, `docker/_common/**` (apps that copy from it) or
the workflow itself changes, or by hand. It only names the app; the
version comes from `docker/<app>/VERSION` and the steps are in the shared
`build-image.yml`:

1. All-in-one apps: `test_lib.sh` (shared helpers) and `dry_run.sh <app>`
   (trial run of the start-up); a failure stops the build before any push.
2. All-in-one apps: `bash ../_common/capture-meta.sh` in `docker/<app>` — pulls
   each upstream image and saves its config to `meta/<name>.json` (that's why
   `meta/` is git-ignored).
3. QEMU + Buildx, log in to GHCR with `GITHUB_TOKEN`.
4. Build `linux/amd64,linux/arm64` (or the `platforms:` input), push
   `:<VERSION>`, `:<VERSION>-<short commit>` (never overwritten, for
   rollback) and `:latest`. VERSION is this image's own version,
   separate from the upstream version in `x-casaos.version`.

Raise `docker/<app>/VERSION` whenever the image changes (new upstream tag, script fix).
Cache uses `scope=<app>` so apps don't evict each other's build cache.
Keep `workflow_dispatch:` — update-upstream.yml starts the build with it.

## platforms.yml (MOS)

`platforms/generate.py` turns every `Apps/<app>/` into a MOS Hub template,
written into this repo's root (`docker/<Name>.json` for one-container apps,
`compose/<Name>/` for the rest, plus `maintainer.json`). `just deploy` and the
`platforms.yml` workflow both regenerate them. Write the app for ZimaOS as
usual and never edit those generated files. After adding or changing an app,
run `just platforms-preview --app <app>` and read `_platforms/report.md`. When
an app needs something different on MOS, put only that in
`platforms/mos/overrides/<app>.yml`. See `platforms/README.md`. The generator
relies on the conventions in COMPOSE.md: `x-casaos.main` and `port_map` naming
the web port, data under `/DATA/AppData/$AppID`, and `[ZIMAOS-IP-ADDRESS]` for
the server address.

## Where the checker runs

Only in GitHub Actions: `validate.yml` runs `.github/scripts/check_changed.py`
(check_app.py on each changed app, plus `docker compose -f
Apps/<app>/docker-compose.yml config -q`). On a pull request it checks the apps
changed since the merge-base and deploys nothing. `release-store.yml` calls it
alongside `build` and `deploy` needs both, so an app with an ERROR stops the store
from publishing. There it checks every app, on a push as well as on
workflow_dispatch (update-upstream.yml and move_pin.sh start the store with `gh
workflow run`), so an app an earlier push broke cannot slip out with a later
push that does not touch it. Every app is checked and each ERROR becomes a
`::error file=...::` annotation. Nothing runs it locally on its own (`just
deploy` and `tools/ship_app.sh` don't); `just check` (stops at the first app
with an ERROR) and `just check-all` are optional.

## update-upstream.yml

Runs every day at 03:00 UTC, or by hand. It finds every `docker/*/Dockerfile`
and every VERSION-only `docker/<app>/` by itself, so a new app needs no change
here — only the shapes below.

1. `python .github/scripts/update_upstream.py --write`. For each
   `FROM <image>:<tag>` line it lists the registry's tags (Docker Hub, GHCR or
   any v2 registry, anonymously) and takes the newest tag **of the same shape**:
   the tag with its digit runs replaced by `\d+` must match (`0.19.2` →
   `0.19.10`, `v1.31.4` → `v1.32.0`, `RELEASE.2026-09-16T00-00-00Z` → a later
   date). Betas, `latest` and digit-less tags (`debian:trixie-slim`) are skipped.
   A `# auto-update: hold` comment on the line above a FROM freezes it;
   `# auto-update: keep-major` only lets the first number stay the same
   (Odoo: `20.0-20261015` → newer `20.0-` builds, never `21.0-`);
   `# auto-update: keep-minor` the first two (PHP `8.5.12` → `8.5.13`, never `8.6.0`).
   Images that only publish `latest` plus one tag per git commit (`ghcr.io/ente/*`)
   are pinned to a 40-character commit tag, or a `sha-<short sha>` tag
   (strava-dawarich-sync); those follow `latest` (the line moves
   to the commit tag with `latest`'s digest), and `x-casaos.version` may be the
   first 7 characters of the main image's commit tag.
2. For each app that changed it also: raises the patch in
   `docker/<app>/VERSION`; in the compose, sets `version:` if the FROM whose tag
   equalled it moved, sets `update_at:` to today, puts
   `- Updated <name> <old> to <new>, ...` first under `release_notes.en_US: |-`,
   and rewrites every `<image> <old>` / `<basename> <old>` mention to the new tag.
3. Commits as github-actions[bot], pushes to main, then `gh workflow run
   build-<app>.yml` for each changed app that has a Dockerfile, and
   `release-store.yml` (a GITHUB_TOKEN push does not trigger workflows on its
   own; release-store checks every app before it publishes).
4. It never touches a compose pin (`image: ghcr.io/hsinghhira/<app>:1.2.3`).
   `build-image.yml` moves the pin with `.github/scripts/move_pin.sh` after the
   image is pushed (forward only; `<version>-<commit>` rollback pins and
   `:latest` apps are left alone), commits it, and starts `release-store.yml`,
   `platforms.yml` and `update-readme-svgs.yml`. So a failed build leaves every
   app installable on its last good image. Pinned apps' `build-<app>.yml` need
   `contents: write` and `actions: write` (the checker says so).

So for the bumper to keep an AIO app current, the app must have:
- pinned, numeric FROM tags in the exact `FROM <image>:<tag> AS img-<svc>` form;
- `x-casaos.version` equal to the main image's FROM tag, character for character;
- `release_notes:` written as `en_US: |-` followed by `      - ` bullets, with the
  image list as `<basename> <tag>` (AppFlowy) or `<image> <tag>` (AFFiNE);
- `x.y.z` in `docker/<app>/VERSION`, and `workflow_dispatch:` (but no
  `AIO_VERSION:`) in `build-<app>.yml`. The bumper commits only `docker/` and
  `Apps/`: GITHUB_TOKEN may not push `.github/workflows` (that is why all its
  runs failed until 2026-11-23).

Wrapper apps (`WRAPPER.md`) are bumped the same way: their single
`FROM <image>:<tag>` line needs no `AS img-`, and `x-casaos.version` is that tag.

`check_app.py` warns when one of these is off.

### Tracked third-party apps (VERSION-only docker/<app>/)

A simple app (upstream image in the compose) is bumped too once it has a
`docker/<app>/` holding **only** a `VERSION` file: `just track <app>` writes it
from `version:` (`just track-all` does every app that has no `docker/<app>/`).
Here VERSION is **the main image's upstream tag** — the same value as
`x-casaos.version` (`6.3.1`, `v1.2.3`, `20.0-20261015`, any shape) — not
IceStore's own `x.y.z` as in all-in-one and wrapper apps. track refuses an app
whose `version:` is not the main image's tag, whose tag is moving (`latest`,
`main`, no digits) or a short commit hash, whose main image is
`ghcr.io/hsinghhira/*`, or that already has a Dockerfile.

The bumper takes the image of the x-casaos `main:` service as the main image
(its tag must equal VERSION, which the checker enforces; otherwise the bumper
skips the app with a warning) and bumps it with the same tag rules as FROM lines; other pinned `image:` lines in
the compose (databases, redis, ...) are bumped too, but only the main image
sets `version:` and VERSION. It edits the `image:` lines as text (no YAML
reformatting), sets `update_at:`, adds the release-notes line and refreshes
`<image> <tag>` mentions. Nothing is built and `move_pin.sh` is not involved.
To hold or limit an image, put `# auto-update: hold`, `keep-major` or
`keep-minor` on the line right above its `image:` line: the only `#` comment
the checker allows in a compose file besides the thumbnail/screenshot ones.
The checker requires VERSION-only folders to hold nothing else, VERSION to be
the tag of some `image:` in the compose, and no `build-<app>.yml`.

Simple apps without `docker/<app>/` are not touched: with `:latest` ZimaOS sees
new digests on its own; a pinned tag is bumped by hand.

Besides one page per app and the homepage, `build.py` writes `404.html`
(GitHub Pages serves it for any missing path, so all its links are absolute),
`app/index.html` (sends `/app/` to the homepage) and `CNAME` (the custom
domain from `site.json` `base_url`, currently `https://icestore.app/`).

## What site/build.py reads from Apps/<app>/

| Source | Used for |
|---|---|
| folder name | page URL `app/<folder>/` (lower-cased) |
| `x-casaos.title` / `tagline` / `category` | name, subtitle, category chip (README front matter can override) |
| `x-casaos.main` service `image` | the image:tag chip |
| main service published ports | port chips; the first one builds the service links `http://localhost:<port><path>` |
| main service `environment:` + `x-casaos.envs` | the Variables tab (values of password/secret/token/key variables are shown as `change-me` unless they start with `$`) |
| `x-casaos.repo` | "View source" (front matter `source` overrides) |
| `README.md` body | the Introduction tab; the first `# Title` line is dropped |
| `README.md` front matter | see `APP_README.md` |
| `README.md` front matter `variables:` | the Variables tab, after the compose variables, one heading per `group` (defaults are shown as written, not redacted) |
| `icon.*`, `screenshot*.*` | icon and slider (png, webp, jpg, jpeg, gif, svg) |
| `x-casaos.index` | default service path when front matter has no `services` |
| whole compose file | the Docker Compose tab (secrets redacted) |

Category → schema.org type mapping in `build.py` knows `productivity`,
`finance`, `media`, `developer`, `social`, `home automation`, `network`... Anything
else is `UtilitiesApplication`. That's only SEO; use the fixed category list in
`COMPOSE.md`.
