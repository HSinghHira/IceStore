---
site: https://github.com/RiDDiX/RetroArr
source: https://github.com/RiDDiX/RetroArr
screenshots: [Dashboard, Library, Game details, Statistics]
keywords: [games, retro, emulation, library, arr, prowlarr, igdb, Sonarr]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: RETROARR_HTTPS_PORT
    group: Web
    default: ""
    description: >-
      A second port for HTTPS with a self-signed certificate. Leave empty
      for plain HTTP only.
  - name: RETROARR_TRUSTED_PROXIES
    group: Web
    default: ""
    description: >-
      Reverse proxy ranges whose forwarded headers RetroArr trusts.
---

# RetroArr

RetroArr organizes your PC and retro console games. It scans your library, fetches covers and details, tracks updates and DLC, finds downloads through Prowlarr or Jackett, and lets you play retro games in the browser.

## Features

- Scans PC and retro console games
- Covers, details and ratings from IGDB and ScreenScraper
- Updates and DLC tracking
- Prowlarr, Jackett and download client support
- Play retro games in the browser with EmulatorJS
- Steam and GOG library sync

## How to use

1. Open the RetroArr config folder in the Files app and copy the key in apikey.json.
2. Open RetroArr and paste the API key when it asks.
3. Add your game folders and metadata keys in Settings.

## Before you install

Put your games in `/DATA/Media/Games`. RetroArr protects its page with an API key; it is in `apikey.json` in its config folder.
