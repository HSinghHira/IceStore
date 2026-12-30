---
site: https://stackyard.sandobserver.com
source: https://github.com/SandObserver/Stackyard
screenshots: [Home screen, Dashboard editor, General settings, Display settings]
keywords: [dashboard, start page, homelab, widgets, Homepage, Homarr, Dashy, home screen]
variables:
  - name: INITIAL_PASSWORD
    group: Security
    default: ""
    description: >-
      Sets the dashboard password on start until one is set. 15 to
      1024 characters.
  - name: ALLOW_PRIVATE_IPS
    group: Security
    default: ""
    description: >-
      Set to true so the editor may test addresses on your own
      network.
  - name: SOCKET_PROXY_URL
    group: Docker
    default: ""
    description: >-
      Docker socket proxy address for container health badges.
  - name: TRUSTED_PROXY
    group: Network
    default: ""
    description: >-
      Name or address of your reverse proxy.
  - name: SESSION_MAX_AGE_DAYS
    group: Security
    default: ""
    description: >-
      Days a session lasts before you sign in again. Default is
      half a day.
  - name: LOG_LEVEL
    group: Logging
    default: ""
    description: >-
      debug or info or warn or error.
---

# Stackyard

Stackyard is a start page for your server that looks like a phone home screen. Put your apps in a grid with a dock and folders, and add small widgets for the weather, what is playing, DNS blocking, downloads, backups, disk health and what comes next on Sonarr and Radarr. Health badges show up only when something is down. Everything is set up by clicking in the web page.

## Features

- Home screen grid with a dock, folders and several pages
- Widgets for Plex, Jellyfin, Pi-hole, AdGuard, qBittorrent, Sonarr and more
- Live badges from any API and health checks for each app
- Server summary with CPU, memory, disk and network
- Wallpapers, themes and six languages
- Setup in the web page with config import and export

## How to use

1. Open the Stackyard log in ZimaOS and copy the setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8604/admin in your browser.
3. Type the setup code and choose a password.
4. Add your apps and widgets under Dashboard.

## Before you install

The setup code is only in the app's log. Restart the app to get a new one. To test addresses on your own network in the editor, add ALLOW_PRIVATE_IPS with the value true. More settings are in the Variables tab; add them in the app settings.
