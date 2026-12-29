---
source: https://github.com/JMBeresford/retrom
screenshots: [Library, Home, Game details]
keywords: [games, game library, emulation, retro games, roms, emulators, Steam, LaunchBox, Playnite]
services:
  - { name: Web page, path: /, icon: globe }
---

# Retrom

Retrom is a game library for your emulation collection. Point it at your game files and it sorts them by platform, downloads covers and details from IGDB, and lets you play from the web client or the desktop apps on every computer in the house. Its database runs inside the app.

## Features

- Library sorted by platform, with covers and game details
- Play many systems in the browser with built-in emulators
- Desktop apps for Windows, macOS and Linux that install and launch games
- Cloud saves and emulator settings shared between devices
- Metadata from IGDB and Steam

## How to use

1. Copy your games into the app's library folder, one folder per platform.
2. Open Retrom from your dashboard and follow the first setup.
3. Add /app/library as a library, then let Retrom scan it.

## Before you install

Put your games in the app's library folder (`/DATA/AppData/retrom/library`), one folder per platform, then add `/app/library` as a library in Retrom and scan it. The first start downloads the built-in database and takes a few minutes. For covers and game details, get a free IGDB client id and secret from Twitch and add them in Retrom's settings. The desktop apps connect to `http://[ZIMAOS-IP-ADDRESS]:7768`.
