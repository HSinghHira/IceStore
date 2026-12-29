---
name: icestore
description: Use when adding or updating an app in IceStore (the HSinghHira/IceStore GitHub repo), the community app store for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS (MOS Hub templates generated from the same Apps/ folder), especially an all-in-one app that bundles several upstream images (database, auth, API, web, workers) into one container built by GitHub Actions. Produces the Apps/ folder (docker-compose.yml with x-casaos, README.md with site front matter), the docker/ build folder (Dockerfile, aio-init.sh, run-svc.sh, supervisord.conf, nginx.conf.tpl, on the shared docker/_common helpers with a CREDENTIALS banner) and the build workflow, adds the icon and upstream screenshots (with the screenshots-hunter script), claims a 61xx port, runs the checker and previews the generated MOS template. Trigger on requests like add an app to IceStore, make an all-in-one or single-container version of an app, port an app to the AppFlowy pattern, bump an app in IceStore, or any edit under Apps/, docker/, platforms/ or build-*.yml in that repo, including making an app work on MOS.
---

# Adding or updating an app in IceStore

IceStore is a GitHub repo (`HSinghHira/IceStore`) that is three things at once:

1. **An app store.** `release-store.yml` runs `IceWhaleTech/build-appstore-action`'s script
   over `Apps/*/docker-compose.yml` and publishes `store.json` (ZimaOS) and
   `store.zip` (CasaOS, ReCasaOS, Homeio) to GitHub Pages at `https://icestore.app/`.
2. **A website.** The same workflow runs `site/build.py`, which makes one page per
   `Apps/<app>/` folder from its compose file, `README.md`, `icon.png` and
   `screenshot-N.png`.
3. **A MOS Hub repository.** `platforms/generate.py` turns every `Apps/<app>/`
   into a MOS template in the repo root (`docker/<Name>.json` install forms,
   `compose/<Name>/` stacks, `maintainer.json`). MOS users add
   `https://github.com/HSinghHira/IceStore` under MOS Hub Settings.

Every app is written once, for ZimaOS, in `Apps/`. CasaOS, ReCasaOS and Homeio
read the same store, and MOS gets a generated copy, so one app serves all five.

Some apps are **all-in-one (AIO)**: a multi-container upstream (AppFlowy: Postgres,
Redis, MinIO, GoTrue, API, worker, search, web, admin, mail) is rebuilt as one
image with one port and one `/data` folder, pushed to `ghcr.io/hsinghhira/<app>`
by `.github/workflows/build-<app>.yml`. AppFlowy is the reference example.

## Which kind of app?

- **Simple** — upstream is one image that just needs env vars, a port and a
  volume. Only `Apps/<app>/` is needed. Use `templates/docker-compose.simple.yml`.
- **Wrapper** — a simple app that needs a secret unique to each install (an
  encryption key, a session or JWT secret) and doesn't make one itself. The
  image is upstream's plus one start script that makes the secret on first
  start and keeps it in the data folder. Needs `Apps/<app>/`, `docker/<app>/`
  (`Dockerfile`, a start script) and `build-<app>.yml`. Read
  `references/WRAPPER.md`. Pocket ID is the example.
- **All-in-one** — upstream needs two or more containers to work, or the user
  asks for a single-container version. Needs `Apps/<app>/`, `docker/<app>/` and
  `build-<app>.yml`. Read `references/AIO.md` before writing anything.

If unsure, ask the user. Do not turn a simple app into an AIO build.

## Order of operations

1. **Claim a port.** Ports are `6101`–`6199`; AppFlowy has `6101`. An app with
   many ports (more than about 4) gets a block of 30 in `6600`–`6699` instead
   (`ports.py --block`; Ente Garage 6600, Ente MinIO 6630, Ente SeaweedFS 6660). Run
   `scripts/ports.py --repo <checkout>` (or with no `--repo` to download the repo
   from GitHub). It reads every `Apps/*/docker-compose.yml`, so there is no ledger
   file. If it cannot reach the repo, ask the user which ports are taken. Never
   guess. Older apps outside 61xx only show as warnings; leave their ports alone.
   **6101–6199 is full (Nov 2026).** New apps take the next free numbers in
   6690–6899 (Reelsaw 6690, Lemmary 6691, Fluxer 6692–6694, KyIdentity
   6695, ...); `ports.py` falls through to that range by itself and the
   checker accepts it. **6690–6899 filled up too (Nov 2026); the user
   opened 7000–7099 next**, then 7100–7199, and new apps now run straight
   on through 7200–7299, 7300–7399 and so on up to 7999 without asking
   (Dec 2026), then 8100–8999 once 7999 filled (Dec 2026; the user
   approved it; ask before going past 8999), and
   `ports.py` falls through to it. A port a
   protocol fixes (DNS on 53, KyDNS) is published as itself; it is in
   `FIXED_PORTS` in both scripts. Never publish a web page on a port
   browsers block (ERR_UNSAFE_PORT: 6000, 6566, 6665–6669, 6679, 6697,
   10080 and a few below 6000); `BROWSER_BLOCKED` in both scripts skips and
   flags them. KyDNS on 6697 and Ente SeaweedFS on 6665–6669 shipped that way.
2. **Gather upstream facts first**: every image and pinned tag, ports, env vars
   (the full list of settings people can change, from upstream's `.env`
   example, config reference and docs — not just what its compose file sets;
   it becomes the README `variables:` list),
   health endpoints, the upstream `docker-compose.yml` and nginx/reverse-proxy
   config, data paths, whether images are amd64+arm64. Look things up; do not
   recall tags from memory. The repo's own bumper finds the newest tag the
   way the daily job will (`import update_upstream as u; u.newest(image,
   tag)`, `u.list_tags(image)` from `.github/scripts/`), and the registry API
   gives each image's architectures and `Entrypoint`/`Cmd`/`WorkingDir`/`User`
   without Docker. Also decide here whether the app works with
   `PUBLIC_URL` on localhost (`references/COMPOSE.md` §7): OIDC/OAuth servers
   don't, and need the `[ZIMAOS-IP-ADDRESS]` placeholder.
3. **AIO only: write `docker/<app>/`** from `templates/aio/`, following
   `references/AIO.md`. Copy logic from `examples/appflowy/docker/appflowy/` when
   the templates don't cover something (MinIO/Silo, mail, native binaries, a web
   image with a non-80 port).
4. **AIO only: write `.github/workflows/build-<app>.yml`** from
   `templates/build-workflow.yml`.
5. **Write `Apps/<app>/docker-compose.yml`** per `references/COMPOSE.md`.
6. **Write `Apps/<app>/README.md`** per `references/APP_README.md`, always with
   `keywords:` in the front matter (5 to 12 search words: what it does, its
   category words and the products it replaces, e.g. `[notes, whiteboard,
   Notion, Miro]`; `APP_README.md` "keywords" has the rules), and add
   `icon.png` (upstream's own logo; the roadmap icon in
   `site/static/img/roadmap/` when it is the right one).
6a. **Screenshots: always, for every new app, before shipping.** Follow the
   screenshots-hunter skill (`.claude/skills/screenshots-hunter/SKILL.md`)
   steps 2–5 for this one app, in the same commit as the app:
   `python .claude/skills/screenshots-hunter/scripts/hunt.py find <app>`,
   look at every candidate with Read, keep 1–4 real upstream screenshots
   (best wide desktop view first), then
   `hunt.py add <app> <img> ... --captions "Home|Editor"`, which writes
   `screenshot-N.png`, `screenshot_link`, `thumbnail` and the README
   `screenshots:` captions. Look further (docs site, release notes, official
   demo) before giving up. Only when upstream truly has none, run
   `hunt.py skip <app> "<reason>"` and tell the user why the app shipped
   without screenshots. Its rules apply: never a made-up, edited or
   third-party image, never an icon as a screenshot.
6b. **Root `README.md` and `readme/*.svg`: leave them alone.** Do not run
   `.github/scripts/readme_svgs.py` and do not commit `README.md` or `readme/`
   with an app. `update-readme-svgs.yml` redraws them on `main` after the push
   or merge and commits "Update README pictures" itself
   (`references/REPO.md`). Never read the SVGs either: they are hundreds of KB
   of glyph paths.
6c. **Roadmap.** `site/roadmap.json` lists planned apps for the site's
   `/roadmap/` page; the page also lists every app in `Apps/` on its own,
   faded and labelled "Live", so never add live apps there. When a planned app
   is added, its entry drops out of the planned list by itself once the
   app's source link (README `source:`, else x-casaos `repo:`) is the same
   GitHub repo as the entry's `url` (case does not matter). If
   the entry's `url` is not that repo (a Docker Hub page, a GitHub org), add
   `"slug": "<Apps folder slug>"` to the entry instead.
6d. **MOS.** Run `just platforms-preview --app <app>` from the repo root and
   read `_platforms/report.md`. Fix anything listed as an error or "not
   carried into the MOS form" that matters. If the app needs something
   different on MOS (a different format, a setting removed, left out with a
   reason), put only that in `platforms/mos/overrides/<app>.yml`
   (`references/REPO.md` § platforms.yml). Never edit the generated
   `compose/`, `docker/*.json` or `maintainer.json`; `just deploy` and the
   `platforms.yml` workflow rewrite them.
6e. **Bundles: check every new app against them.** `site/bundles.json` holds
   the ready-made bundles on the site's `/bundles/` page (`*arr Stack`, `Home
   Cinema`, `Retro Gaming`, `LinuxServer.io Apps`, ...); each lists its apps
   by `Apps/` slug in `apps`, or matches them with a `match` glob (Ky Suite:
   `ky*`, nothing to add). List them with
   `python3 -c "import json;[print(b['id'],'|',b['name'],'|',b['tagline']) for b in json.load(open('site/bundles.json'))]"`
   and read the `desc` of any that look close. Add the app's slug to every
   bundle a visitor of that bundle would expect to find it in, next to the
   apps it works with (Doplarr, a Discord bot that sends requests to
   Sonarr and Radarr, goes in `arr-stack` after `requestrr`; Kometa, which
   builds Plex collections, in `home-cinema`; a browser-tab emulator in
   `retro-gaming`). It is not compulsory: an app that fits no bundle's theme
   goes in none, so never stretch a theme or invent a bundle for one app.
   One rule is fixed: every app on a `lscr.io/linuxserver/*` (or
   `linuxserver/*`) image goes in `linuxserver`, as well as any themed one.
   Ready-made bundles have no size limit (the 40-app limit is only for the
   stores visitors build in My bundle). Don't touch `desc` unless the app
   is a headline name the bundle should mention; `desc` only names apps
   that are in the bundle. Slugs that aren't in `Apps/` only warn in the
   site build and are dropped, so ship the bundle change after the app.
   `tools/ship_app.sh` stages only the app's own files, so commit
   `site/bundles.json` on its own ("Add <App> to the <Bundle> bundle") and
   ship it the way the user wants site changes shipped (for this repo's
   owner: a pull request). Tell the user which bundles the app went into,
   or that it fits none. When updating an app, check again only if what it
   does changed.
7. **Run the checker**: `python3 scripts/check_app.py <repo root> <app>`. Fix every
   ERROR. The real check is in GitHub Actions (`validate.yml`: on every pull
   request and before every store publish; an ERROR there stops the store).
   Nothing runs it locally on its own; running it here while you write the app
   is optional but catches errors before they block the store. Read each WARN
   and fix it or tell the user why it stays. Then go through
   `references/CHECKLIST.md` for what the script cannot see.
8. **Deliver** the files in the repo's own layout (`Apps/<app>/...`,
   `docker/<app>/...`, `.github/workflows/build-<app>.yml`). If the repo is attached
   or on the user's computer, write them there; otherwise zip them in that layout.
   Tell the user which port you used, how many screenshots the app got (or
   why none), what the MOS report said, and what to verify on first install
   (below).
   To push with the repo script, run `bash tools/ship_app.sh <app>` (it does
   not run the checker; GitHub Actions does after the push): the
   `tools/*.sh` files are committed without the executable bit (100644), so a
   direct call in a fresh worktree says Permission denied. It also needs no
   uncommitted changes to tracked files outside that app: it commits first, then
   `git pull --rebase` refuses and the commit stays unpushed. For a fix across
   several apps, edit and ship one app at a time.

### Porting an app from the old ZimaAppStore

The user sometimes copies app folders from the old store into `Apps/` (often
untracked, with names like `StoatChat` or `ZimaBrainCE`). Treat each as a new
app built from the old manifest, not as an edit:

- Rename the folder to the app id (lowercase, dashes). On Windows a case-only
  rename needs two steps (`mv X X.tmp; mv X.tmp x`; `git mv` for tracked ones).
- Rename `thumbnail.*`, `thumbnail-1.*`, ... to `screenshot-1.*`,
  `screenshot-2.*`, ... in that order; every image URL changes to IceStore's
  jsdelivr path.
- New id `com.icestore.<app>` (the old store's installs are a different store
  anyway), a new 61xx port, `TZ=$TZ`, `PUID=$PUID`/`PGID=$PGID`.
- Throw away every fixed secret and `CHANGEME` password in the old file; make
  them per install (wrapper, aio-init, or the app's own first-run setup).
- Re-check the old manifest against upstream's current setup. The Stoat one
  had wrong internal ports and a WebRTC port range mapped to other numbers;
  the old ZimaBrain one claimed arm64 for an amd64-only image.
- A multi-container manifest becomes an AIO app; a single image with a
  secret becomes a wrapper (`references/WRAPPER.md`). Never an inline
  shell `entrypoint:`/`command:` script in the compose file (see below).
- Mention every old port and id in `release_notes`.

The folder name is the app's id everywhere: lowercase letters, digits and dashes
(`appflowy`, `immich`, `paperless-ngx`). It is the `Apps/` folder, the `docker/`
folder, the compose `name:`, the main service name, the image name
`ghcr.io/hsinghhira/<app>`, the workflow `build-<app>.yml` and the site URL
`app/<app>/`.

## Non-negotiable rules

- **IceStore names only.** Repo `HSinghHira/IceStore`; images via
  `https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@main/Apps/<app>/<file>`;
  `x-casaos.id: com.icestore.<app>`; Dockerfile
  `org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"`.
  Never write `ZimaAppStore` or `com.hiraappstore` in a new app. An existing app
  keeps its old `x-casaos.id` if people have already installed it — changing the
  id makes the store treat it as a different app.
- **No shell scripts or shell variables in `docker-compose.yml`.** ZimaOS
  replaces `$` in the compose file twice, so `$$f` reaches the shell as an
  empty string (Disk Monitor's first version failed with
  `can't create .tmp: Read-only file system` / `cannot write ` this way).
  Only ZimaOS's own `$TZ`, `$PUID`, `$PGID` and `$AppID` may appear. Any
  start-up logic (secrets, passwords, a changed port) goes in a wrapper image
  (`references/WRAPPER.md`). Older apps with inline `entrypoint:` scripts
  (vscode, vscodium, ntfy, claudecode, omniroute, opengym) are suspect.
- **No `#` comments in `docker-compose.yml`.** Explanations go in x-casaos fields
  (`references/COMPOSE.md`). Shell, Dockerfile, nginx and supervisord files may
  and should have comments.
- **Every variable in `x-casaos.envs` must also be in `environment:`.** ZimaOS
  only shows the variables in `environment:`; a described-but-missing variable
  can't be set. (This bug was in the first AppFlowy manifest.)
- **Short compose, full list in the README.** `environment:` holds only what
  is needed to start (`TZ`, `PUBLIC_URL`, admin email/password). Every other
  setting a person might change — sign-up, email/SMTP, sign-in providers,
  feature switches, API keys, log level — goes in the README front matter
  `variables:` list, which the site shows in the Variables tab. People add
  those in the ZimaOS app settings. `aio-init.sh` must read every one, with
  missing or blank meaning "use the default" (`references/COMPOSE.md` §8,
  `references/APP_README.md`, `references/AIO.md` §3.5).
- **Every install gets its own secrets.** A secret in the compose file is the
  same for everyone who installs the app, so no compose file ships one. AIO
  apps make them in `aio-init.sh` (`/data/state/secrets.env`); a simple app
  whose secret must be unique and that doesn't make one itself becomes a
  wrapper image (`references/WRAPPER.md`). Only an app that makes the secret
  itself when it's missing may leave it out entirely.
- **One number, four places.** The app's 61xx port is the published port,
  `x-casaos.port_map`, the port in the `PUBLIC_URL` default in the compose file,
  and the port in the `PUBLIC_URL` default in `aio-init.sh`. The container port of
  an AIO app is always `8080`.
- **Addresses people must type use one placeholder:** `http://[ZIMAOS-IP-ADDRESS]:<port>`,
  in the compose default (only when the app can't work on localhost), the
  envs descriptions, the tips, the description and the README
  (`references/COMPOSE.md` §5 and §7). When it is required, the tips and the
  README's "Before you install" say so first and plainly, and aio-init shows
  a "set PUBLIC_URL to ..." page instead of redirecting browsers to localhost
  (`references/AIO.md` §3.5). Prefer making the app follow the browser's
  address when it can (`references/AIO.md` §3.7).
- **Apps upstream says need a domain and HTTPS** (Fluxer, Stoat: Caddy edge
  with Let's Encrypt, `FLUXER_DOMAIN`): don't bundle a TLS server. Replace the
  edge with the nginx gateway, ship `PUBLIC_URL=http://[ZIMAOS-IP-ADDRESS]:<port>`
  with the guard page, derive every scheme/host/port/origin variable from
  PUBLIC_URL in aio-init, and tell people plainly (tips, README, envs, logs)
  what works over plain http and that for the rest they point a reverse proxy
  or tunnel with their domain at the port and set `PUBLIC_URL=https://chat.example.com`.
  Fluxer (`docker/fluxer`) is the example. Apps that cannot run at all
  without it, or need Docker itself (Openship), stay on the roadmap.
- **Upstream pins images by digest only** (Fluxer's release compose): find the
  version tag with the same digest (registry API, `update_upstream.digest`)
  and pin that tag, so the bumper can follow it.
- **More patterns (Nov 2026 batch; copy the named app):**
  - *No published image*: build from the release tarball in a wrapper-kind
    image (one `FROM`, `ADD .../archive/refs/tags/<tag>.tar.gz`, supervisord
    for several processes, a DB from apt). Select, Kith, Kestello, Root
    Cellar. `x-casaos.version` = the release tag; the checker's "not the tag
    of any FROM" warning is expected there.
  - *Upstream image has no shell* (distroless, chiseled): add
    `COPY --from=busybox:<x.y.z>-musl /bin/busybox /bin/busybox` and
    `RUN ["/bin/busybox","--install","-s",...]` (byagent, Trackhop); a COPY
    is not a second FROM, so the wrapper check still passes. A `FROM
    scratch` image has no /etc/passwd: write `USER 0:0`, not `USER root`
    ("unable to find user root") (Vikunja).
  - *Image sets its own data-path ENV* (Vikunja `VIKUNJA_DATABASE_PATH=/db/...`):
    a `${VAR:-default}` in the start script never fires; override it with
    `ENV` in the wrapper Dockerfile.
  - *Postgres in a wrapper*: apt/apk PostgreSQL with a pinned major (PGDG
    on Debian bases) plus supervisord and a small svc.sh, using lib.sh's
    `pg_*` helpers in the start script (Wiki.js, PLANKA). MariaDB in an
    s6 (linuxserver) image: an s6 longrun with `--init-file`, a wait
    oneshot before the app's init, `--no-defaults` (Alpine's my.cnf has
    skip-networking) (BookStack). On Alpine always add
    `postgresqlNN-contrib` (PLANKA's migration needs pg_trgm).
  - *Apps that rewrite localhost*: Joplin swaps a `POSTGRES_HOST` of
    127.0.0.1/localhost for `host.docker.internal` when RUNNING_IN_DOCKER;
    use the socket dir (`/run/postgresql`) as the host instead.
  - *CORS that needs a public URL*: Vikunja won't start with CORS on and no
    `service.publicurl`; same-origin UIs need no CORS, so default it off.
  - *Probe the backend, not the proxy*: Baserow's Caddy treats
    `127.0.0.1` as a custom site domain ("Site not found"); point
    credentials.sh at the backend port (8000).
  - Real installs caught all four of the above after green CI builds: a
    passing image build proves little, so read upstream's init/migration
    needs (extensions, host checks) before shipping.
  - Six more real-install bugs (Nov 2026, all fixed in 1.0.1; check each
    one in a new wrapper):
    - *openssl*: lib.sh's `ensure_secret` calls openssl; on an image
      without it, an empty value is saved silently. Install openssl
      (`apk add openssl`; Nexterm) or confirm upstream already ships it
      (Homarr does). Changing lib.sh rebuilds all ~110 images, so fix it
      per app.
    - *setpriv and programs that reopen /dev/stderr* (php-fpm, Apache):
      Docker hands stdout/stderr to the image's user (root), so php-fpm
      fails "failed to open error_log (/proc/self/fd/2)" (Firefly III) and
      httpd fails "could not open error log file /dev/stderr" (LinkStack).
      Before the `exec setpriv`, run
      `chown <user> "/proc/$$/fd/1" "/proc/$$/fd/2"`. Use `$$`, never
      `/proc/self` (inside chown that is chown itself), and don't add
      `2>/dev/null` to it. 1.0.1 shipped with both mistakes.
    - *Django apps*: read upstream's `ALLOWED_HOSTS` default; Tandoor's is
      empty, so it answers 400 to everything. Set `*` in the start script.
      Read the app's own `createsuperuser` flags too; Healthchecks' takes
      only `--email` and `--password`.
    - *Folders the app checks for*: make every configured folder in the
      start script (slskd's `/downloads/incomplete`).
    - *Cookies*: every app on one ZimaOS shares one host, and browsers
      share cookies across ports. A Next.js app that trusts `NEXT_LOCALE`
      breaks when another app sets it. Rename the cookie in `.next` with a
      grep-guarded sed in the Dockerfile (Spliit).
  - *App forces the Secure cookie flag*: when PUBLIC_URL is http, aio-init
    puts `proxy_cookie_flags ~ nosecure;` in the nginx location (AsoBeast).
  - *First admin*: put the setup token / bootstrap secret / a signup key in
    the CREDENTIALS banner (Fluxer, Gami.Fied, Inkling inserts a hashed
    signup key once its tables exist, Kith runs `setup db` with a made
    password). Apps that write the first password to a file: tell people the
    Files app path (KyIdentity, KyRecovery).
  - *Bind-mount ownership*: images running as a fixed non-root user can't
    write the root-owned folder ZimaOS makes; use `user: "0:0"` unless the
    image's entrypoint chowns it (KyRecovery does).
  - *Alpine base*: BusyBox has no `sed -u` (run-svc log prefixes) and
    `exec` can't run a shell function (`exec as_x ...` exits 127): `apk add
    sed setpriv` and `exec setpriv ...` directly (OpenSignup).
  - *A fixed image after a broken first release*: ZimaOS keeps the old
    `:latest` after uninstall and reinstalls from it. Pin the compose image
    to the image version in `docker/<app>/VERSION`
    (`ghcr.io/hsinghhira/<app>:1.0.1`) and give `build-<app>.yml`
    `contents: write` and `actions: write`. Don't move the pin by hand: after
    each successful push the build runs `move_pin.sh`, which commits the new
    pin and restarts the store, so a failed build never points installs at a
    missing tag (OpenSignup).
  - *NEXT_PUBLIC_* baked at build*: build with placeholder words, fill them
    in on start from a pristine copy of `.next` (OpenSignup's fill-public.mjs).
  - *Upstream image is amd64 only*: add `platforms: linux/amd64` to the
    app's `build-<app>.yml` (build-image.yml builds amd64+arm64 by
    default and fails with "no match for platform in manifest") and list
    only `amd64` in x-casaos `architectures` (Disk Monitor, Password Pusher).
  - *Quote every x-casaos text value that looks like a number*
    (`developer: "9001"`, `version: "1.2"`). ZimaOS reads x-casaos as JSON
    into text fields; a bare number fails and the installed app shows as
    stopped with no menu (copyparty). The checker flags it.
  - PHP 8.5 images have opcache built in: never `docker-php-ext-install opcache`.
  - *s6-overlay image that needs Redis*: wrapper adds `redis-server` with apt
    and an s6 longrun (`svc-redis`, depends on `init-folders`; touch
    `init-wait-for-redis/dependencies.d/svc-redis`) (Paperless-ngx).
  - *s6 app plus whole upstream side images* (Paperless-ngx Full: PGDG
    Postgres as an s6 longrun before `init-wait-for-db`, Tika and Gotenberg
    as `FROM <img>:<tag> AS img-<name>` copied to `/opt/rootfs/<name>` and
    started by s6 with `chroot`, their ENV captured by a
    `FROM img-<name> AS env-<name>` + `RUN env` stage; `privileged: true`
    for the /proc and /dev mounts). The checker allows `img-` side stages
    in a wrapper and the bumper moves them.
  - *MySQL 8 needed* (Ghost): run the official `mysql:8.4.x` image as a chroot
    service with its own entrypoint (MYSQL_* env, `/var/lib/mysql` bind) under
    `# auto-update: keep-major`; MariaDB from apt is fine where upstream uses
    MariaDB (Youtarr: `mariadb-install-db` + temp server in aio-init).
  - *Upstream ships a known default login* (Umami admin/umami): a one-shot
    built-in job hashes the per-install password with pgcrypto `crypt()` and
    updates the row only while it still has the default hash (Umami).
  - *Chroot service hard-codes 8080*: sed its config template in
    `chroot_extra` on every start (Penpot frontend 8080 → 9001); nginx
    `proxy_pass` on variables uses a DNS resolver that ignores /etc/hosts, so
    give such services 127.0.0.1 addresses, not hostnames.
  - *Upstream already ships an all-in-one image that makes its own secrets*
    (Tracearr `supervised-x.y.z`): use it as a simple app.
  - The dry run runs unprivileged in CI: never `mkdir` a path outside `$DATA`
    (like `/videos`) in aio-init before the `AIO_DRY_RUN` exit.
  - SVG-only icons: render with headless Edge on Windows
    (`msedge --headless=new --default-background-color=00000000
    --window-size=512,512 --screenshot=icon.png page.html`).
  - The tips checker reads "…:6710. " or "…1.20. " as a step number: don't
    end a sentence with a port or an IP in `tips.before_install`.
  - *Upstream entrypoint migrates before its own supervisord starts*
    (Warracker): start PostgreSQL with `pg_ctl` in the start script, run
    upstream's entrypoint with a handoff script as its command; the handoff
    stops that PostgreSQL and execs supervisord with an added
    `[program:postgres]` (`[include]` appended to upstream's conf).
  - *App code lives in the volume* (LinkStack `/htdocs`): `cp -a` the folder
    aside in the Dockerfile and copy it in when the bind folder is empty.
  - *Upstream default login* that the app reads from env on first run
    (Certimate `CERTIMATE_ADMIN_*`, Semaphore `SEMAPHORE_ADMIN_*`, slskd
    `SLSKD_PASSWORD`, NoteDiscovery's login off / `admin`): the wrapper fills
    in a per-install password and prints it in the CREDENTIALS box.
  - *Same image run as web + worker + Redis* (Gramps Web): one wrapper with
    apt redis-server and supervisord, every data path pointed into `/data`.
  - Simple apps (DokuWiki, Suwayomi, SnappyMail) have no build; their
    check is the `Build and publish app store` run and the app page.
  - Skip a duplicate of an app already in the store (File Browser vs File
    Browser Quantum).
  - *Image built in another HSinghHira repo* (IceTools: its own repo, CI
    and smoke test): `Apps/<app>/` only, image `ghcr.io/hsinghhira/<app>:x.y.z`
    pinned, `x-casaos.repo` pointing at that repo. The checker then treats it
    as a simple app (no `docker/<app>/` needed); bump the pin by hand after a
    release there.
- **One source for every OS.** Write the app only in `Apps/` (and `docker/<app>/`
  for builds). The MOS generator relies on `x-casaos.main` and `port_map` naming
  the web port, data under `/DATA/AppData/$AppID`, `$TZ`/`$PUID`/`$PGID`, and
  `[ZIMAOS-IP-ADDRESS]` for the server address; it maps each to MOS. Breaking
  those conventions breaks the MOS template too. MOS-only differences go in
  `platforms/mos/overrides/<app>.yml`, never in `Apps/`.
- **Pin every upstream tag** in the Dockerfile `FROM ... AS img-<name>` lines.
- **AIO apps are kept current by `update-upstream.yml`** every day: it bumps
  the FROM tags, `docker/<app>/VERSION`, `version`, `update_at` and `release_notes`, then
  starts the build. Write a new AIO app in the shapes it reads (`REPO.md`
  § update-upstream.yml) and don't tell the user to bump versions by hand. A
  new app needs no change to the workflow.
- **Simple apps with a pinned upstream tag**: run `just track <app>` so the
  daily bumper keeps them current too (it writes `docker/<app>/VERSION` = the
  main image's upstream tag, which must equal `version:`; REPO.md § Tracked
  third-party apps). Their VERSION is the upstream tag, not an IceStore x.y.z.
- **Write `tips.before_install` for a 4th grader**: short steps, everyday words,
  a blank line between steps.
- **Validate before calling it done**: the checker, plus `bash -n` on shell files
  (the checker does this), plus a dry run of `aio-init.sh` (`references/AIO.md`
  shows how).

## Tell the user to verify on first install

- The GitHub Action `Build <app>` finished and the package
  `ghcr.io/hsinghhira/<app>` is **public**. A new GHCR package can start out
  private, and ZimaOS can't pull a private image. Check it once in the package's
  settings on GitHub.
- The store release ran after the image existed. Both workflows run on the same
  push, so a brand-new app may appear in the store a few minutes before its
  image is pullable.
- MOS: after the push, the `platforms.yml` run is green and the app shows in
  MOS Hub after **Refresh** (amd64-only apps are hidden on ARM machines).
- The log shows every service started and the healthcheck turns healthy within
  `start_period`.

## Files in this skill

- `references/REPO.md` — the IceStore tree, the workflows, what the site reads,
  and the MOS generator (`platforms/README.md` in the repo has the full rules).
- `references/COMPOSE.md` — compose and x-casaos rules, variables, secrets, tips.
- `references/AIO.md` — how the all-in-one image works and how to port a new app.
- `references/WRAPPER.md` — upstream image + a start script for per-install secrets.
- `references/APP_README.md` — per-app README front matter, sections and images.
- `references/CHECKLIST.md` — the final human check.
- `templates/` — compose (simple and AIO), README, workflow, and `aio/` skeletons.
  Placeholders look like `__NAME__`; the checker fails while any are left.
- `examples/appflowy/` — the complete, working AppFlowy app in repo layout.
- `scripts/ports.py`, `scripts/check_app.py` — need Python 3 and `pyyaml`
  (`pip install pyyaml --break-system-packages`).
