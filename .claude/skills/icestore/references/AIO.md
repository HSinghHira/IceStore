# AIO.md — all-in-one images (docker/<app>/)

One image, one port (8080 inside, 61xx outside), one `/data` folder, many
upstream services. `examples/appflowy/docker/appflowy/` is the working reference;
`templates/aio/` is the skeleton with `__PLACEHOLDERS__` and `APP-SPECIFIC` markers.

## 1. How it runs

```
docker start
 └─ aio-init  (ENTRYPOINT, runs as root, once per start)
     1. PUBLIC_URL check, defaults (default port = the app's 61xx port)
     2. /data/state/secrets.env: make missing secrets with openssl, read them back
     3. /etc/hosts: upstream service names → 127.0.0.1
     4. every /opt/rootfs/<svc>/: hosts, resolv.conf, /proc, /sys, /dev/shm, /dev nodes,
        stdout/stderr fifos
     5. nginx.conf.tpl → /etc/nginx/aio.conf (@GATEWAY_PORT@, @EXTRA_LISTEN@, ...)
     6. /run/aio/<svc>.env for every service, then container env pass-through,
        then /data/state/overrides/<svc>.env
     7. first start only: initdb
     8. exec supervisord
         └─ one [program:<svc>] each → run-svc <svc>
             a. wait for its dependencies (pg, tcp:<port>, http://... health)
             b. start it as one of three kinds (below)
         └─ [program:gateway] → nginx on 8080 (+ the PUBLIC_URL port)
```

Logs: every line is prefixed `[<svc>]` by run-svc, `[init]` by aio-init.
`AIO_DRY_RUN=1` stops aio-init after step 6 (config files a setting is written
into, like AFFiNE's `config.json`, are already written by then, so check them too). Every path can be moved with
`AIO_DATA`, `AIO_ROOTFS`, `AIO_META`, `AIO_RUN`, `AIO_HOSTS`, `AIO_NGINX_TPL`,
`AIO_NGINX_OUT`, which is how it is tested outside Docker (§6).

## 2. Three kinds of service

| Kind | What it is | Use for | AppFlowy |
|---|---|---|---|
| built-in | installed with apt in the base image, started by an explicit `case` in run-svc.sh | Postgres, Redis, nginx gateway, any single static binary you extract (MinIO/Silo) | postgres, redis, silo, gateway |
| native | binary copied out of its image into the base image; started with its image's entrypoint/cmd/env/workdir from meta, without chroot | glibc or static servers that need a real `/proc` or misbehave in a chroot | cloud, worker, search (Rust) |
| chroot | the whole upstream filesystem at `/opt/rootfs/<svc>`, started with `chroot --userspec` and its image's entrypoint/cmd/env/workdir/user | everything else: Alpine/musl images, Node, Python, Go apps with assets | gotrue, admin, web, mailpit |

Choose **chroot** by default — it runs the image exactly as upstream ships it.
Choose **native** only for a binary that runs on Debian trixie (glibc ≥ the one it
was built against, or static) and has a reason to avoid the chroot. Choose
**built-in** for data stores, so the Postgres/Redis version is under your control.

Base image is `debian:trixie-slim`. Postgres comes from the PGDG apt repo.

## 3. Porting a new app, step by step

### 3.1 Make the service table first

From upstream's `docker-compose.yml`, `.env` example and docs, list each
service before writing code:

| svc | image:tag | kind | listens on | waits for | health URL | data path | env vars |
|---|---|---|---|---|---|---|---|

Rules for the table:
- **Pin tags.** Check the registry for the current release; don't use `latest`.
- **Check arm64.** If any image lacks arm64, remove `linux/arm64` from the
  workflow and `arm64` from `x-casaos.architectures`, and tell the user.
- **Unique ports.** All services share 127.0.0.1. `8080` is the gateway's. If two
  services want the same port, move one with its env var (AppFlowy's admin
  frontend: `PORT=3100`). If an image's port can't be changed, the others move.
- **Postgres major version** = what upstream's compose uses (and any extension:
  `postgresql-16-pgvector`). Once users have data, changing the major version
  needs a dump/restore, so pick it carefully.
- Drop optional extras (AI services, pgAdmin) and say so in `release_notes`.

### 3.2 Dockerfile

- One line per upstream image, exactly `FROM <image>:<tag> AS img-<svc>`.
  capture-meta.sh reads this pattern; `<svc>` is lowercase and equals the
  supervisord program name and `/opt/meta/<svc>.json`.
- Pin a tag with numbers in it, in the form upstream releases use (`0.19.2`,
  `v1.31.4`, `2026.8.4`). The daily bumper (`REPO.md`, update-upstream.yml)
  only moves a tag to a newer one of the same shape. To keep it from moving,
  put `# auto-update: hold` on the line above, with the reason. When a new
  major needs a data migration the app can't do itself (Odoo), put
  `# auto-update: keep-major` there instead: newer tags with the same first
  number are still taken. `# auto-update: keep-minor` keeps the first two
  (Kestello: PHP `8.5.x` patches, not `8.6`, until APCu builds on 8.6).
- Built-ins: add apt packages. Extracting a binary (Silo):
  a small `debian:bookworm-slim` stage that `find`s it and `install -D`s it to
  `/out/...`, then `COPY --from=` that stage.
- Native: a stage that copies the image's `/` to `/r/<svc>` and installs only the
  binary (plus its `/app` data folder, if any) — see AppFlowy's `rust-bins` stage.
- Chroot: `COPY --from=img-<svc> / /opt/rootfs/<svc>/`.
- Keep `COPY meta/ /opt/meta/`, the four script/config copies, `EXPOSE 8080`,
  the `HEALTHCHECK`, `ENTRYPOINT ["/usr/local/bin/aio-init"]`, and the LABEL
  `org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"`.

### 3.3 supervisord.conf

One `[program:<svc>]` per service, all with
`command=/usr/local/bin/run-svc %(program_name)s`. Priorities: 10 data stores,
20 storage/mail, 30 auth, 40 main API, 50 workers/frontends, 60 gateway,
99 the shared `[program:credentials]` banner (3.8; not a run-svc service).
Postgres gets `stopsignal=INT` and `stopwaitsecs=60`. Priority only orders the
starts; real ordering comes from the waits in run-svc.sh.

### 3.4 run-svc.sh

Copy the template. Edit only the marked blocks:
- `NATIVE="..."` — native service names (AppFlowy writes this as
  `case $svc in cloud|worker|search) native=1`; either form works).
- the wait `case` — each service waits for what it connects to at startup.
  Specs: `pg`, `tcp:<port>`, `http://127.0.0.1:<port>/<health>`. The gateway
  waits for the main API, so the container health only goes green when the app
  is up. Waits give up after 15 minutes and supervisord restarts the service.
- the built-in `case` — exact commands for postgres, redis, nginx, and any
  extracted binary (load its env with `load_env "$RUN/<svc>.env"` first).

The generic part below needs no changes.

### 3.5 aio-init.sh

- `PUBLIC_URL` default: the same as the compose file (`COMPOSE.md` §7):
  `http://localhost:<61xx>`, or `http://[ZIMAOS-IP-ADDRESS]:<61xx>` when the
  address must be set. For the placeholder, swap it for localhost so the
  services start, log what to do, and write the "set PUBLIC_URL" note for
  every other host (copy both from `docker/trackie/aio-init.sh`):

  ```bash
  PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:6164}
  case $PUBLIC_URL in
    *"[ZIMAOS-IP-ADDRESS]"*)
      log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
      PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
  esac
  ...
  # host is localhost: anyone on another address gets a note, not a redirect
  GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
  case $host in
    localhost|127.0.0.1) cat > "$GUARD_FILE" <<'EOF'
  if ($host !~* "^(localhost|127\.0\.0\.1)$") {
      return 503 "... set PUBLIC_URL to http://$host:6164 and save ...\n";
  }
  EOF
      ;;
    *) : > "$GUARD_FILE" ;;
  esac
  ```

  and put `include @GUARD_FILE@;` in every `server` block of the template.
  The box itself, the healthcheck and service-to-service calls use localhost
  and still get through. Without this, an OIDC app left on localhost sends
  every browser to `http://localhost:<port>/...`, which looks broken
  ("unknown-session", a blank page) instead of saying what is wrong.
- `mkdir -p` one folder per stateful service under `$DATA`.
- Chroot services: call `prep_chroots` (lib.sh). Mounts only one service needs
  (its data folder, `/media`, `/dev/dri`) go in `chroot_extra <dir> <name>`,
  which must end with `return 0`. `CHROOT_SHM_SIZE=512m` when upstream sets
  `shm_size`.
- CREDENTIALS banner (3.8): `cred_reset`, then `cred_add` for every login the
  user needs and `cred_note` for how to sign in the first time. Wrap addresses
  in `cred_url` so localhost shows as `<your ZimaOS IP>`. Never log passwords
  anywhere else. A `cred_add` value is always the real login, also when the
  user set it in the app settings: `cred_add PASSWORD "$ADMIN_PASSWORD"`, never
  `"(the one you set in ADMIN_PASSWORD)"` or `"admin (only for the first
  sign-in)"`. Hints go in a `cred_note`. When only a hash is known, skip the
  `cred_add` and say so in a `cred_note`.
- `ensure_secret NAME BYTES` for every secret (DB password, JWT secret, S3 keys,
  admin password...). Secrets that two services share are one secret used in both
  env files — that's the main benefit over the multi-container compose.
- `/etc/hosts` line: every service name from upstream's compose
  (`appflowy_postgres`, `appflowy-minio`...). Then upstream defaults like
  `http://appflowy_gotrue:9999` keep working unchanged.
- `INTERNAL_PORTS`: every port any service listens on. The gateway also listens
  on the PUBLIC_URL port unless it collides with one of these. This exists
  because some services call `PUBLIC_URL` from inside the container (server-side
  rendering, OAuth callbacks); inside the container `localhost:6101` must reach
  the gateway too.
- `write_env <svc> ...` for **every** native and chroot service, even if it only
  gets `TZ` — run-svc.sh reads `/run/aio/<svc>.env` and fails without it.
  Copy upstream's env block. Browser-facing URLs use `$PUBLIC_URL` plus the path
  the gateway serves (`$PUBLIC_URL/gotrue`, `$PUBLIC_URL/minio-api`, `ws://.../ws/v2`).
  Service-to-service URLs use the hosts names or 127.0.0.1. Point every data
  directory into `$DATA`.
- **Wire up every setting** — the compose `environment:` and every README
  `variables:` entry (`COMPOSE.md` §8). People add README ones in the ZimaOS
  app settings, so they arrive as ordinary container variables. Each one
  reaches its service in one of three ways, and a missing or blank value must
  always mean "use the default":
  1. **The service reads it by its own name** (`GOTRUE_DISABLE_SIGNUP`,
     `MAILER_HOST`): forward it with `pass_env <svc> '<regex>'`, which copies
     matching container variables into `/run/aio/<svc>.env` and **skips blank
     ones**. Never use a bare `env | grep '^PREFIX_' >> ...`: it forwards
     `NAME=` too, and an empty value written after the default replaces it
     (env files are read top to bottom, last one wins). The checker rejects it.
  2. **AIO needs a default or a derived value** (SMTP that falls back to the
     built-in mail viewer, an OAuth redirect URI built from `PUBLIC_URL`): use
     `"NAME=${NAME:-default}"` inside `write_env`. `:-` treats blank as unset.
  3. **Upstream has no variable for it** (a key in its config file, or a value
     several services share): read the variable in aio-init and write it where
     it belongs — e.g. with `jq` into the app's `config.json` — on **every**
     start, so changing it in ZimaOS later works. When it is blank, leave the
     file alone — unless aio-init wrote that key on an earlier start; then
     take it out again, so blank really means "default" and a value someone
     set by hand is never wiped. AFFiNE's `set_json` does exactly this (it keeps
     the names it wrote in `/data/state/settings-applied`); copy it from
     `IceStore/docker/affine/aio-init.sh`. The checker counts a variable named
     as the first argument of `set_json` as read.
  Watch for apps that copy env vars into a config file or database once and
  ignore them afterwards (AFFiNE does this with `config.json`). For those,
  route the variable through way 3, or a change after install silently does
  nothing.
- Keep the overrides loop (`/data/state/overrides/<svc>.env`) and the
  `AIO_DRY_RUN` exit.
- First-start database: the `pg_*` helpers from lib.sh (3.8). If the app needs
  databases, roles or extensions that it doesn't create itself, make them once
  with a temporary server, right after `pg_initdb`:

  ```bash
  pg_setup /usr/lib/postgresql/16/bin
  if pg_is_new; then
    log "first start: creating the database"
    pg_initdb --data-checksums
    pg_start_local
    pg_psql -c "CREATE ROLE app LOGIN PASSWORD '${APP_DB_PASSWORD}';" \
            -c "CREATE DATABASE app OWNER app;"
    pg_stop_local
  fi
  ```

  `pg_initdb` makes the superuser `postgres` (`PG_SUPERUSER` changes it) with
  `$PG_PASSWORD`; extra arguments go to initdb. `pg_psql` takes `-d <db>`,
  `-v name=value` and a heredoc like psql. The trial run stops before this
  part, so the checker looks for `pg_setup` before the first `pg_*` call.

### 3.6 Data inside a chroot

A chroot service sees only `/opt/rootfs/<svc>`. Anything it writes there is
**lost on update**, because the image is replaced. If a chroot service keeps
data, bind-mount a `/data` folder into it in aio-init's rootfs loop, after the
`/proc` mount, and give it to the service's user:

```bash
# APP-SPECIFIC: persistent folder for the chroot service "app" at /app/data
if [ "$(basename "$d")" = app ]; then
  mkdir -p "$DATA/app" "$d/app/data"
  mountpoint -q "$d/app/data" || mount --bind "$DATA/app" "$d/app/data"
  uid=$(awk -F: '$1=="node"{print $3":"$4}' "$d/etc/passwd")
  [ -n "$uid" ] && chown -R "$uid" "$DATA/app"
fi
```

AppFlowy needs none of this: its chroot services are stateless and its native
services write to `$DATA` directly.

### 3.7 nginx.conf.tpl

Copy the `location` blocks from upstream's own nginx config or reverse-proxy
docs and point each at `127.0.0.1:<port>`. Keep `listen @GATEWAY_PORT@;` and
`@EXTRA_LISTEN@`. Any other `@TOKEN@` must have a matching `sed -e "s/@TOKEN@/..."`
in aio-init (AppFlowy uses `@WEB_PORT@`, read from the web image's
`ExposedPorts`). Long requests (imports, websockets, streaming) need their own
timeouts and buffering settings — copy them from upstream. Set
`client_max_body_size` to what uploads need.

The checker reads aio-init literally: each token needs `s/@TOKEN@/` with `/`
as the delimiter. A value with slashes (a URL, a path) goes through
`sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }` first:
`-e "s/@WEB_ROOT@/$(sed_escape "$WEB_OUT")/g"`.

`proxy_set_header` in a `location` drops **every** `proxy_set_header` from the
`server` block (nginx inherits them only when the location sets none). Put
shared ones (Host, X-Forwarded-*, `Accept-Encoding ""`) at server level, or
repeat all of them in the location.

Upstream reverse-proxy configs often strip a path prefix (Caddy
`uri strip_prefix /api`). In nginx that is `location /api/ { proxy_pass
http://127.0.0.1:14702/; proxy_redirect / /api/; }` plus `location = /api` for
the bare path. Stoat's template has the full set (api, ws, autumn, livekit...).

**Make the app follow the browser's address when you can**, so it works from
the LAN IP, localhost and a domain at once, whatever `PUBLIC_URL` says:
- A web app built with placeholders for runtime injection (Vite apps with
  `VITE_API_URL=__VITE_API_URL__`, upstream `inject.js`): look at the built
  bundle first (`docker pull`, or download the last layer). If the
  placeholders are strings in one env object
  (`{VITE_API_URL:"__VITE_API_URL__",...}`), replace the quoted string with an
  expression: `"__VITE_API_URL__"` → `(location.origin+"/api")`, host →
  `location.host`. Check the result with `node --check` on a `.mjs` copy.
  Don't write the placeholder names literally in aio-init (the checker reads
  `__NAME__` as a leftover template placeholder): `P=__VITE_` then
  `"${P}API_URL__"`.
- An API that hands the client addresses from its config (Stoat's root
  config lists the websocket, file and voice URLs): rewrite them per request
  with `sub_filter_types application/json; sub_filter_once off;
  sub_filter '@PUBLIC_URL@' '$proxy_x_forwarded_proto://$http_host';` and the
  same for `ws://`/`wss://` (a `map` from `$proxy_x_forwarded_proto`). It needs
  `proxy_set_header Accept-Encoding "";` so the response isn't compressed.
- Not possible for OIDC/OAuth servers (Logto, GoTrue, Authentik): their issuer
  and redirect URIs are fixed and checked. Those apps need the
  `[ZIMAOS-IP-ADDRESS]` placeholder and the guard page (§3.5).

Static web apps (a Node image that only serves `dist/`) don't need a chroot
service: copy the files out (`COPY --from=web-dist /app/dist /opt/<app>-web/`),
fill in the placeholders in aio-init on every start into a world-readable
folder outside `$RUN` (aio-init's `umask 077` would hide it from nginx), and
serve them with `root ...; try_files $uri /index.html;`.

### 3.8 Shared folder (docker/_common), .gitignore, workflow

`docker/_common/` holds what every all-in-one app shares; do not copy these
into `docker/<app>/`:

- `capture-meta.sh`: the workflow runs `bash ../_common/capture-meta.sh` from
  `docker/<app>`.
- `lib.sh`: `log`, `ensure_secret NAME BYTES [PREFIX]` and `ensure_b64 NAME
  BYTES` (both set `NEW_<NAME>=1` when just made), `secret NAME`, the banner
  helpers `cred_reset`, `cred_add LABEL VALUE`, `cred_note TEXT`, `cred_url URL`,
  `prep_chroots` (with the app's `chroot_extra`), and the Postgres helpers
  `pg_setup`, `pg_is_new`, `pg_initdb`, `pg_start_local`, `pg_psql`,
  `pg_stop_local`, `as_pg`. aio-init.sh sources it from
  `/usr/local/lib/icestore/lib.sh`; the list at the top of lib.sh says what
  each one does.
- `credentials.sh`: the CREDENTIALS banner. `[program:credentials]`
  (priority 99, `autorestart=false`, `startsecs=0`) waits for the URL it is
  given (use the HEALTHCHECK path), then prints every `cred_add` line in a
  `####` box. It is plain sh, so wrapper images use it too (WRAPPER.md). It prints on every boot, so users never have to dig for logins.
  Apps with open sign-up still add `URL` and a note like
  `cred_note "Create your account on first visit"`.

The Dockerfile copies them with `COPY --from=common lib.sh credentials.sh
/usr/local/lib/icestore/`. `build-<app>.yml` is a short file that calls the
shared `.github/workflows/build-image.yml` (which passes
`build-contexts: common=docker/_common`) and also builds on
`"docker/_common/**"`, so a shared fix rebuilds every app on it. A change to
`_common` should be tested on one app first. The checker enforces all of this
for apps whose Dockerfile has `COPY --from=common`.

Guardrails, because one change here reaches every app on it:

- Only app-neutral code goes in `_common`. Never rename a function or change
  what an argument means; add a new function instead.
- `build-image.yml` runs `sudo bash .github/scripts/test_lib.sh` (prep_chroots
  and the Postgres helpers, on the runner's own PostgreSQL) and
  `bash .github/scripts/dry_run.sh <app>` (section 6) before building, so a
  broken change fails the build and the last good image stays in place. Run `just test <app>` before pushing a `_common` change.
- Every build also pushes `<VERSION>-<short commit>`, a tag that is never
  overwritten; pin it in the compose file to roll back.

The ignore file must be named `.gitignore`
(with the dot) and contain `meta/`. The workflow comes from
`templates/build-workflow.yml` with `__APP__` replaced. The image version goes
in `docker/<app>/VERSION` (one line, `1.0.0` to start), never in the workflow:
GITHUB_TOKEN may not push workflow files, so the bumper could not raise it there.
Editing `build-image.yml` rebuilds nothing; each app uses it on its next build.
Keep `workflow_dispatch:` in the workflow and `x.y.z` in VERSION; the bumper
needs both.

### 3.9 Compose file

`templates/docker-compose.aio.yml`: container port 8080, published 61xx,
`privileged: true` if there is any chroot service, `/data` volume, healthcheck
path = the Dockerfile HEALTHCHECK path, memory limit sized for all services
together (AppFlowy: 3072M limit, 512M reservation).

## 4. Updating an AIO app

`update-upstream.yml` does steps 1, 3 and 4 every day on its own
(`REPO.md`). Do them by hand only for a held tag, a shape change (`pg16` →
`pg17`, a new major scheme) or when the user asks; step 2 is always by hand.
After an automatic bump, if upstream added env vars, ports or services, step 2
still has to happen.

1. Check every upstream image's releases. Change the `FROM` tags.
2. Read upstream's changelog and compose diff for new env vars, ports, services
   or migrations, and mirror them in aio-init.sh / run-svc.sh / nginx.conf.tpl.
   A new env var people might set needs both, in the same change: wire it into
   aio-init.sh (§3.5; it only reaches the service if named there, usually in a
   `pass_env` pattern) and add it to the README `variables:` list (`COMPOSE.md`
   §8), or people can't set it in the app settings. The checker can't spot one
   missing from both (Tianji `AI_GATEWAY_ALLOW_PRIVATE_URL`, PullMD
   `PULLMD_IMAGE_HOSTING`).
3. Raise the version in `docker/<app>/VERSION`.
4. Update `x-casaos.version`, `update_at`, `release_notes` (new tags) in the compose.
5. Run the checker and the dry run.

## 5. Known traps

- `FROM` line not in the exact form → capture-meta skips it → run-svc fails with
  "missing /opt/meta/<svc>.json". capture-meta now fails the build instead.
- A service without `write_env` → run-svc exits at `mapfile < $RUN/<svc>.env`.
- No `privileged: true` → `/proc` isn't mounted in chroots; many runtimes fail
  in odd ways. aio-init logs "procfs is NOT mounted".
- Hardcoded port drift: the 61xx port appears in compose (published, port_map,
  PUBLIC_URL, descriptions, tips) and aio-init's default. The checker compares
  the machine-readable ones; read the text ones yourself.
- Blank variables: ZimaOS passes a variable someone left empty (or added
  without a value) as an empty string. Anything that forwards them as-is
  overrides the default with nothing (gotrue reads `GOTRUE_DISABLE_SIGNUP=`
  as invalid). Use `pass_env` or `${NAME:-default}`.
- A setting that is in the compose file or the README list but never read by
  aio-init.sh does nothing. The checker flags every such name that aio-init.sh
  neither mentions nor matches with a `pass_env` pattern or `set_json`.
- Pass-through prefixes overlap (`APPFLOWY_` also matches `APPFLOWY_WORKER_`).
  Harmless, but put service-specific prefixes on the service that owns them.
- S3 storage: AppFlowy uses Silo (`pgsty/silo`), the community fork of MinIO,
  extracted as one binary and started as a built-in. Reuse that stage and run-svc
  case for any app that needs S3 instead of picking a new S3 server.
- First start is slow (initdb, migrations, every service waiting in turn). Set
  the healthcheck `start_period` and the "wait about N minutes" tip to match.
- `PUBLIC_URL` left on localhost: browsers on other devices are sent to
  `localhost` (Stoat: dark screen and "Couldn't fetch Stoat configuration from
  'localhost:6167'"; Trackie/Logto: redirect to `localhost:6165/unknown-session`).
  Follow the browser's address where possible (§3.7), otherwise ship the
  `[ZIMAOS-IP-ADDRESS]` placeholder with the guard page (§3.5).
- Distroless images (`gcr.io/distroless`, Stoat's Rust services) have no
  `/bin/sh`, so run-svc's "cd to WorkingDir" wrapper fails in their chroot.
  Start the command by its full path from `/` instead (in run-svc's
  start-up tweaks after the meta is read: `cmd=("$workdir/${cmd[0]#./}" ...);
  workdir=""`). Check `Entrypoint`/`Cmd`/`WorkingDir`/`User` of every image
  before writing run-svc (`docker image inspect`, or the registry API).
- Changing a service's command (Logto's `db seed` + `alteration deploy`,
  AFFiNE's migration, LiveKit's `--config`): override `entry`/`cmd` in run-svc
  right after the meta is read, as AFFiNE, authentik and Trackie do.
- Apps whose database schema is only upgraded by a separate command (Logto:
  `npm run cli db alteration deploy latest`) must run it before every start,
  or the daily bumper's next image breaks the app.
- One-off jobs (bucket creation, setting a first admin password) are built-in
  programs with `autorestart=unexpected`, `exitcodes=0`, `startsecs=0` that wait
  for their service, do the job idempotently and `exit 0` (ente's `s3init`,
  Tianji's `admin`).
- A service that can't work until the person finishes a setup step (Trackie
  before it is registered in Logto) must not crash-loop and hold up the
  gateway: log what to do and `exec sleep infinity`, let the gateway and the
  healthcheck wait for something that is up (Logto), and show a note page via
  `error_page 502 503 504 = @not_ready`.
- An image published for amd64 only while its files are architecture-free (a
  static web build, Stoat's for-web): `FROM --platform=linux/amd64 <image>:<tag>
  AS web-dist` (not `img-`, so capture-meta skips it) keeps arm64 builds
  working. Per-commit tags have no numeric shape the bumper can follow, so put
  `# auto-update: hold` above them.
- WebRTC (LiveKit, coturn): media ports must have the **same number inside and
  outside** the container, because the server tells browsers which port to
  use. Use one TCP and one UDP 61xx port (`rtc.tcp_port`, `rtc.udp_port`), not
  a range mapped to other numbers, and set `node_ip` from `PUBLIC_URL` when it
  is an IP. Browsers only allow microphone and camera over HTTPS or on
  localhost, so say so in the tips.
- The checker reads aio-init literally: `write_env <svc>` must appear once per
  service on its own line (not in a loop over names), and so must each
  `pass_env <svc> '<regex>'`. Use an array for a shared environment:
  `write_env api "${STOAT_ENV[@]}"`.
- Writing these files from a Python heredoc mangles `\` (line continuations,
  `\n`, regex escapes). Write them with the editor tool, or check every `\` after.
- Built-in Mailpit, blank SMTP login: AppFlowy 0.22.1+ API and worker send no
  email while the SMTP user name or password is blank. When their mail host is
  the built-in viewer, give those services stand-ins for the blank values (it
  accepts any login). Not GoTrue: Go refuses to send a password over an
  unencrypted connection, so keep its login blank there. Copy
  `docker/appflowy/aio-init.sh` in the repo (d2058fc; `examples/` predates it).

## 6. Testing without Docker

The dry run checks secrets, env files and the nginx config with no root and no
Docker. `just test <app>` (`.github/scripts/dry_run.sh`) does all of this, on a
first boot and a restart, and fails on a missing env file, a leftover
`@TOKEN@` or an empty CREDENTIALS banner. By hand (from the repo root):

```bash
D=$(mktemp -d); mkdir -p $D/data $D/rootfs $D/run $D/meta; cp /etc/hosts $D/hosts
AIO_DATA=$D/data AIO_ROOTFS=$D/rootfs AIO_META=$D/meta AIO_RUN=$D/run AIO_HOSTS=$D/hosts \
AIO_NGINX_TPL=docker/<app>/nginx.conf.tpl AIO_NGINX_OUT=$D/nginx.conf AIO_DRY_RUN=1 \
AIO_LIB=docker/_common/lib.sh AIO_CRED_FILE=$D/credentials \
bash docker/<app>/aio-init.sh
cat $D/nginx.conf; head $D/run/*.env
CRED_WAIT_SECONDS=0 AIO_CRED_FILE=$D/credentials bash docker/_common/credentials.sh
```

Run it a second time with a few README variables set and one left blank
(`MAILER_HOST=smtp.example.com MAILER_PORT= ...`): the set one must appear in
the right env file or config file, the blank one must not appear at all.

Look for: every service has an env file, `listen 8080;` plus `listen <61xx>;`,
no `@TOKEN@` left in nginx.conf, URLs built from the right PUBLIC_URL. If nginx
is installed, `nginx -t -c $D/nginx.conf`.

With Docker available, the full test is:

```bash
(cd docker/<app> && bash ../_common/capture-meta.sh)
docker buildx build --load --build-context common=docker/_common -t <app>-test docker/<app>
docker run --rm --privileged -p 61xx:8080 -v "$PWD/test-data:/data" <app>-test
```
