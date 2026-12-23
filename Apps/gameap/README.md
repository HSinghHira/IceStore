---
site: https://gameap.com
source: https://github.com/gameap/gameap
screenshots: [Dashboard, Games]
keywords: [game server, control panel, Minecraft, Counter-Strike, Rust, Valheim, Pterodactyl, hosting]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_LOGIN
    group: First install
    default: "admin"
    description: >-
      The first admin user name.
  - name: ADMIN_EMAIL
    group: First install
    default: "admin@localhost"
    description: >-
      The first admin email.
  - name: ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The first admin password. Blank makes a random one, shown in the
      CREDENTIALS box.
  - name: GRPC_EXTERNAL_HOST
    group: Nodes
    default: ""
    description: >-
      Your ZimaOS IP address or host name, for GameAP Daemon to connect
      to.
  - name: GRPC_EXTERNAL_PORT
    group: Nodes
    default: "7424"
    description: >-
      The node port GameAP Daemon connects to.
  - name: FILES_DRIVER
    group: Files
    default: "local"
    description: >-
      local, or s3 with the FILES_S3_ENDPOINT, FILES_S3_ACCESS_KEY_ID,
      FILES_S3_SECRET_ACCESS_KEY, FILES_S3_BUCKET and FILES_S3_REGION
      settings.
  - name: LOGGER_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info or error.
---

# GameAP

GameAP is an open source control panel for game servers. Install, start, stop and update servers for Counter-Strike, Minecraft, Rust, ARK, Valheim and many more games, on one or many machines, with a web console, file manager and user rights.

## Features

- Dozens of games ready to install, with mods
- Start, stop, restart and update servers
- Web console and file manager
- Many machines with GameAP Daemon
- Users, rights and two-factor sign-in
- Plugins and an API

## How to use

1. Open the app logs and find the CREDENTIALS box.
2. Sign in to GameAP as admin with that password.
3. Add a dedicated server with GameAP Daemon, then create game servers on it.

## Before you install

The admin password is made for this install and shown in the CREDENTIALS box in the app logs. GameAP, PostgreSQL and Redis run in one container; game servers run on machines with GameAP Daemon, which connect to port 7424.
