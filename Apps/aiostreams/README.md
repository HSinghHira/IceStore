---
site: https://aiostreams.org/
source: https://github.com/Viren070/AIOStreams
keywords: [stremio, add-on, streaming, torrents, debrid, movies, tv shows]
screenshots: [Dashboard, Stream name preview]
services:
  - { name: Setup page, path: /, icon: globe }
  - { name: Dashboard, path: /dashboard, icon: monitor }
variables:
  - name: AIOSTREAMS_AUTH_PERMISSIONS
    group: Logins
    default: ""
    description: >-
      What each login may do, like alice=admin,bob=proxy|createConfig.
      Permissions are admin, proxy, service, sabnzbd, createConfig and none.
      Logins not listed are admins.
  - name: SECRET_KEY
    group: Server
    default: ""
    description: >-
      The 64-character hex key that encrypts saved setups. Empty means the
      one made on the first start (secrets.env in the data folder). Never
      change it once setups are saved.
  - name: BASE_URL
    group: Server
    default: ""
    description: >-
      Set only if it must differ from PUBLIC_URL.
  - name: DATABASE_URI
    group: Server
    default: "sqlite://./data/db.sqlite"
    description: >-
      Where setups are saved. SQLite in the data folder, or
      postgres://user:password@host:5432/name for your own PostgreSQL.
  - name: DISK_CACHE_DIR
    group: Server
    default: ""
    description: >-
      Folder for the disk caches (usenet segments, NZBs, torrent data).
      Empty means cache in the data folder.
  - name: SYSTEM_LIFECYCLE_ENABLED
    group: Server
    default: "false"
    description: >-
      Let the dashboard System page stop AIOStreams (ZimaOS then starts it
      again).
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      error, warn, info, http, verbose, debug or silly.
  - name: LOG_FORMAT
    group: Logs
    default: "json"
    description: >-
      text or json.
---

# AIOStreams

AIOStreams combines your Stremio add-ons and debrid services into one add-on. It asks all of them at once, then filters, sorts and names the results the way you set, so Stremio shows one clean list of streams instead of many. It also has its own built-in add-ons for torrents, usenet and more, and a dashboard to manage everything.

## Features

- One add-on in Stremio for all your add-ons and debrid services
- Filters for quality, size, language, codec and more
- Sorting and stream names you choose, with templates
- Built-in add-ons, a stream proxy and usenet support
- A dashboard with settings, logs and users

## How to use

1. Set `PUBLIC_URL` before you install (an https address works best).
2. Open `PUBLIC_URL` and sign in with the login from the app log (CREDENTIALS).
3. Add your debrid services and add-ons, set filters and sorting, then save.
4. Press **Install** to add your setup to Stremio.

## Before you install

**Set `PUBLIC_URL`.** It is the address Stremio reaches AIOStreams at, and the install links AIOStreams makes use it. Stremio on the web and on phones only installs **https** add-ons, so point a reverse proxy (such as Nginx Proxy Manager or a Cloudflare tunnel) with your own domain at `http://[ZIMAOS-IP-ADDRESS]:7176` and use that https address. Stremio on a computer also works with `http://[ZIMAOS-IP-ADDRESS]:7176`.

The admin login is in the **CREDENTIALS** box in the app logs; set your own logins in `AIOSTREAMS_AUTH`. Most other settings (presets, built-in add-ons, proxy, caching, limits) are changed on the dashboard's Settings page. Keep `secrets.env` from `/DATA/AppData/aiostreams/data` with your backups: the saved setups can't be read without it. More optional settings are in the Variables tab; add them in the app settings.
