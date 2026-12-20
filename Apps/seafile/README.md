---
site: https://www.seafile.com
source: https://github.com/haiwen/seafile
keywords: [cloud storage, file sync, file sharing, encryption, files, Dropbox, Google Drive]
screenshots: [Sign in, Share link]
services:
  - { name: Seafile, path: /, icon: globe }
  - { name: WebDAV, path: /seafdav, icon: server }
variables:
  - name: ENABLE_SEAFDAV
    group: Features
    default: "false"
    description: >-
      Set to true to turn on WebDAV at /seafdav, like
      http://[ZIMAOS-IP-ADDRESS]:7154/seafdav. Each person makes a WebDAV
      password in their settings.
  - name: ENABLE_GO_FILESERVER
    group: Features
    default: "true"
    description: >-
      Use the faster file server written in Go. Set to false for the older
      C file server.
  - name: SEAFILE_LOG_TO_STDOUT
    group: Server
    default: "true"
    description: >-
      Show Seafile's logs in the app log. Set to false to write them only to
      files in seafile/logs.
  - name: TIME_ZONE
    group: Server
    default: ""
    description: >-
      Seafile's time zone, like Europe/Berlin. Empty uses TZ.
  - name: ENABLE_SEADOC
    group: Features
    default: "false"
    description: >-
      Set to true only if you run SeaDoc (the online document editor)
      yourself and put it at /sdoc-server in front of Seafile.
  - name: SEADOC_SERVER_URL
    group: Features
    default: "PUBLIC_URL/sdoc-server"
    description: >-
      Where your SeaDoc server is, when ENABLE_SEADOC is true.
---

# Seafile

Seafile keeps your files in libraries and syncs them to your computers and phones. It keeps old versions, shares files and folders with links or other people, and can encrypt a library with a password only you know. MariaDB and Redis are built in, in one container.

## Features

- Libraries that sync with the Seafile desktop and mobile apps
- File history, snapshots and a trash to get things back
- Share links with passwords and expiry dates, and upload links
- Libraries encrypted on your own device
- Groups, sharing with other people and folder permissions
- Web previews and WebDAV

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7154` with your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7154` and sign in with the email and password from the app log (CREDENTIALS).
3. Make a library and upload files, or install the Seafile desktop app and add the same address as the server.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7154`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7154`. Uploads, downloads and share links use exactly that address; until it is set, other devices see a page saying what to change. Put your own email in `INIT_SEAFILE_ADMIN_EMAIL`; leave `INIT_SEAFILE_ADMIN_PASSWORD` empty to get a made password, shown in the app log under CREDENTIALS. Both are used only on the very first start, which takes about 3 minutes.

Seafile reads its email settings from a file, not from app settings: to send emails, add `EMAIL_USE_TLS`, `EMAIL_HOST`, `EMAIL_HOST_USER`, `EMAIL_HOST_PASSWORD`, `EMAIL_PORT` and `DEFAULT_FROM_EMAIL` lines to `seafile/conf/seahub_settings.py` in the app's data folder (Files app, `AppData/seafile/data`) and restart the app.
