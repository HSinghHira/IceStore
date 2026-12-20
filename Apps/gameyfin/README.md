---
source: https://github.com/gameyfin/gameyfin
keywords: [games, game library, gaming, downloads, Steam]
screenshots: [Library, Game page, Discover, Plugins]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: APP_URL
    group: Address
    default: ""
    description: >-
      Your public address, like https://games.example.com, when
      Gameyfin is behind a reverse proxy.
  - name: APP_KEY
    group: Address
    default: ""
    description: >-
      The key that encrypts saved settings. Empty uses the one
      made on the first start. Never change it afterwards.
  - name: JAVA_OPTS
    group: Performance
    default: ""
    description: >-
      Extra Java flags, like -Xmx1g for a bigger memory limit.
---

# Gameyfin

Gameyfin turns a folder of your own game installers and files into a library you can browse in the browser, like a game store. It adds covers, descriptions and screenshots from IGDB, Steam or GOG, and lets your friends and family download games from it.

## Features

- Browse your games with covers, summaries, ratings and screenshots
- Collections, favourites and recommendations
- Metadata from IGDB, Steam, GOG and more through plugins
- Several users with roles, game requests and sign-in with OpenID Connect
- Direct downloads, optionally torrents through a plugin
- Backups and restore from the admin pages

## How to use

1. Open Gameyfin from the ZimaOS dashboard and follow the setup wizard to make the admin.
2. Install a metadata plugin (like Steam or IGDB) when it asks.
3. Add a library under Administration, Games with the folder /games.

## Before you install

- **Make the admin right away** in the setup wizard; keep the built-in database (H2).
- **Your games:** add a library with the folder `/games`, which is `/DATA/Media/Games` on ZimaOS.
- **Install a metadata plugin** (Steam, IGDB, GOG) when asked; a library scan needs at least one.
- The IceStore image is upstream's image plus a start script that makes `APP_KEY` for this install (upstream needs one set by hand). It is in `data/.icestore-app-key`; back it up with the data folder, since saved settings are encrypted with it.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Gameyfin is at http://[ZIMAOS-IP-ADDRESS]:7133.
