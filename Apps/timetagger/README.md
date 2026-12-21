---
source: https://github.com/almarklein/timetagger
keywords: [time tracking, timesheets, tags, reports, Toggl]
screenshots: [Timeline and overview (demo)]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TIMETAGGER_CREDENTIALS
    group: Sign-in
    default: ""
    description: >-
      Logins as user:bcrypt-hash pairs, comma separated. Empty
      uses the made admin login.
  - name: TIMETAGGER_PROXY_AUTH_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      true trusts a user name sent by your reverse proxy.
  - name: TIMETAGGER_PROXY_AUTH_TRUSTED
    group: Sign-in
    default: "127.0.0.1"
    description: >-
      Proxy addresses allowed to send the user name.
  - name: TIMETAGGER_PROXY_AUTH_HEADER
    group: Sign-in
    default: "X-Remote-User"
    description: >-
      The header that holds the user name.
  - name: TIMETAGGER_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warning or error.
---

# TimeTagger

TimeTagger is a simple time tracker built around an interactive timeline. Start a timer or add records, describe them with #tags, and zoom from a day to a year. Reports and charts show where your time went.

## Features

- Interactive timeline you zoom from hours to years
- Tag records with
- Reports as PDF or CSV, with totals per tag
- Weekly and daily targets
- Pomodoro timer
- Works offline and syncs between devices

## How to use

1. Find the login in the app log, in the CREDENTIALS box.
2. Open TimeTagger from the ZimaOS dashboard and log in.
3. Press Start, describe what you do with a

## Before you install

- **Your login is made for you**: user `admin` and a password shown in the CREDENTIALS box in the app log (also in `data/.icestore-login`).
- **More users:** set `TIMETAGGER_CREDENTIALS` to `user:bcrypt-hash` pairs separated by commas (make hashes at timetagger.app/cred). It then replaces the made login.
- The IceStore image is upstream's image plus a start script that makes this login (upstream's example uses test:test).

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

TimeTagger is at http://[ZIMAOS-IP-ADDRESS]:7135.
