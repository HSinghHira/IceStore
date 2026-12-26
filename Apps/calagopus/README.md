---
site: https://calagopus.com/
source: https://github.com/calagopus/panel
screenshots: [Servers, File manager, File editor]
keywords: [game server, panel, minecraft, pterodactyl, pelican, wings, hosting, gaming]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      Key that encrypts secrets in the database. Leave it out: one is made on first start and kept in /data/secrets.env. Never change it after setup.
  - name: APP_ENABLE_WINGS_PROXY
    group: Server
    default: "true"
    description: >-
      Let the panel pass browser traffic to Wings nodes, which helps on home networks. Set to false for many nodes or heavy use.
  - name: APP_USE_DECRYPTION_CACHE
    group: Server
    default: "true"
    description: >-
      Keep decrypted values in memory for speed. Set to false to keep them encrypted.
  - name: APP_RATELIMIT_IPV6_PREFIX
    group: Server
    default: "64"
    description: >-
      Group IPv6 visitors by this prefix length for rate limits (0 to 128).
  - name: APP_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Comma-separated IPs or networks of reverse proxies to trust for the visitor's address.
  - name: APP_PASSWORD_ALGORITHM
    group: Server
    default: ""
    description: >-
      Password hashing: argon2 or bcrypt. Leave it out for the default.
  - name: APP_DEBUG
    group: Server
    default: "false"
    description: >-
      Set to true for more detail in the logs.
  - name: REDIS_URL
    group: Server
    default: ""
    description: >-
      A Redis or Valkey server, like redis://192.168.1.20:6379, for caching. Leave it out to run without one.
  - name: SERVER_NAME
    group: Server
    default: ""
    description: >-
      A name for this panel in logs and telemetry.
---

# Calagopus

Calagopus is a web panel for game servers, a ground-up rewrite of Pterodactyl in Rust. Add one or more machines running its Wings agent as nodes, then create, start and stop Minecraft and many other game servers from one page, with a console, file manager, backups, schedules, databases and sub-users. It uses Pterodactyl eggs and can import an existing Pterodactyl or Pelican panel. PostgreSQL is inside the app.

## Features

- Game servers on one or more nodes running Wings
- Console, file manager and file editor in the browser
- Backups, schedules, databases and sub-users
- Pterodactyl-style eggs for Minecraft and many other games
- Import from Pterodactyl or Pelican
- Security keys, two-factor sign-in, API keys and SSH keys

## How to use

1. Open Calagopus from your dashboard.
2. Follow the setup to make the admin account and set the panel address.
3. Add a node and install Wings on the machine that will run the game servers.

## Before you install

Calagopus is the panel only: game servers run on machines with its Wings agent, which you add as nodes afterwards. The setup page opens on your first visit and makes the admin account, so do it right away. Set the panel address there to `http://[ZIMAOS-IP-ADDRESS]:7483` with your IP. The encryption key is made on first start and kept in `/data/secrets.env`; PostgreSQL runs inside the app and keeps everything in the data folder.
