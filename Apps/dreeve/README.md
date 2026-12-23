---
site: https://dreeve.app
source: https://github.com/dreeveapp/dreeve
screenshots: [Dashboard (phone), Heatmap (phone)]
keywords: [Strava, fitness, running, cycling, workouts, Garmin, GPX, sports dashboard, heatmap]
services:
  - { name: Admin panel, path: /admin, icon: grid }
variables:
  - name: IMPORT_MODE
    group: Import
    default: "files"
    description: >-
      files (default) or stravaApi to sync from Strava.
  - name: STRAVA_CLIENT_ID
    group: Strava
    default: ""
    description: >-
      Your Strava API app client ID, for IMPORT_MODE=stravaApi.
  - name: STRAVA_CLIENT_SECRET
    group: Strava
    default: ""
    description: >-
      Your Strava API app client secret.
  - name: STRAVA_REFRESH_TOKEN
    group: Strava
    default: ""
    description: >-
      The Strava refresh token; Dreeve helps you get it on first use.
  - name: ADMIN_PASSWORD_HASH
    group: Admin
    default: ""
    description: >-
      A bcrypt hash of your admin password, used instead of
      ADMIN_PASSWORD.
  - name: ADMIN_ALLOWED_IPS
    group: Admin
    default: ""
    description: >-
      Only these IPs or ranges may open /admin, like 192.168.1.0/24.
  - name: APP_SECRET
    group: Admin
    default: ""
    description: >-
      Signs the admin session. Made for you when empty.
  - name: OIDC_ISSUER_URL
    group: Single sign-on
    default: ""
    description: >-
      Your sign-in server (Authentik, Authelia, Pocket ID, ...).
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      The OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      The OIDC client secret.
  - name: OIDC_ALLOWED_USERS
    group: Single sign-on
    default: ""
    description: >-
      Users allowed to sign in with OIDC.
  - name: DREEVE_API_KEY
    group: API
    default: ""
    description: >-
      Turns on the upload API. Make the key in the admin panel.
  - name: DREEVE_MCP_KEY
    group: API
    default: ""
    description: >-
      Turns on the read-only MCP server at /mcp. Make the key in the
      admin panel.
  - name: TRUSTED_PROXIES
    group: Network
    default: "private_ranges"
    description: >-
      Which proxies may set X-Forwarded headers. Empty when the port is
      open to the internet without a proxy.
  - name: FRANKENPHP_NUM_WORKERS
    group: Performance
    default: "4"
    description: >-
      How many requests at once. 2 on a low-memory NAS.
---

# Dreeve

Dreeve, formerly Statistics for Strava, turns your workouts into a private dashboard: activities, monthly stats, heart rate zones and training load, gear and maintenance, segments, a heatmap of everywhere you have been, milestones and a yearly rewind. Import FIT, TCX and GPX files, sync from Garmin, Polar, Wahoo or Apple Health, or connect your Strava account.

## Features

- Dashboard, activity list, monthly calendar and yearly rewind
- Heatmap, segments, Eddington number and milestones
- Gear stats with maintenance tracking
- Import FIT/TCX/GPX files or sync from Strava, Garmin, Polar, Wahoo and more
- Admin panel for settings, automation rules and backups

## How to use

1. Open the app logs and find the box marked CREDENTIALS.
2. Open Dreeve, sign in to the admin panel and fill in your athlete settings.
3. Drop your .fit, .tcx or .gpx files in /DATA/AppData/dreeve/watch, or upload them in the admin panel. They show up within 5 minutes.
4. To sync from Strava, set IMPORT_MODE=stravaApi and your Strava API keys in the app settings.

## Before you install

Set `APP_URL` to `http://[ZIMAOS-IP-ADDRESS]:7932` with your ZimaOS IP (or your domain) before you start; links and Strava sign-in use it. The admin user is `admin` and its password is made on the first start and shown in the app logs, in the box marked CREDENTIALS; set `ADMIN_PASSWORD` to use your own. Out of the box Dreeve imports files: drop `.fit`, `.tcx` or `.gpx` files in `/DATA/AppData/dreeve/watch`. To sync from Strava instead, create a Strava API app and set `IMPORT_MODE=stravaApi` with its keys ([guide](https://docs.dreeve.app/importing/strava-import/)).
