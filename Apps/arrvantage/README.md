---
site: https://github.com/Kazwahs/arrvantage
source: https://github.com/Kazwahs/arrvantage
screenshots: [Home with needs attention and coming up]
keywords: [arr, dashboard, Sonarr, Radarr, Lidarr, Prowlarr, Plex, Jellyfin, media automation]
variables:
  - name: LOG_LEVEL
    group: Server
    default: "WARNING"
    description: >-
      How much is written to the log: WARNING, INFO, DEBUG or
      ERROR.
  - name: MONITOR_INTERVAL
    group: Alerts
    default: "60"
    description: >-
      Seconds between background checks (30 to 3600). 0 turns them
      off.
  - name: ARRVANTAGE_ALLOW_FRAMING
    group: Server
    default: "false"
    description: >-
      Set to true to show arrVantage inside another dashboard with
      an iframe.
  - name: GUNICORN_THREADS
    group: Server
    default: "4"
    description: >-
      How many requests arrVantage works on at once.
---

# arrVantage

arrVantage brings Sonarr, Radarr, Lidarr, Readarr, Prowlarr, your download clients, Plex, Jellyfin, Emby and Tdarr into one page. It shows what is coming up, what needs attention and what is downloading, records outages and can alert you by ntfy, Discord, Telegram, email and more.

## Features

- Needs attention list for stalled downloads, unreachable apps, health warnings and low disk space
- Coming up calendar for episodes, movies, albums and books
- Download cards for qBittorrent and SABnzbd
- Media server status for Plex, Jellyfin, Emby and Komga, and Seerr requests
- Service history and alerts by ntfy, Discord, Telegram, email, Slack, Pushover, Gotify or webhook
- Several users with roles, eleven themes and backup and restore

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8582 in your browser.
2. Follow the setup wizard to make your admin account.
3. In Settings, add each of your apps with its address and API key.
4. Go back to Home to see everything in one place.

## Before you install

arrVantage is still young, so expect changes between versions. Use your ZimaOS address, not localhost, when you add the other apps. More settings are in the Variables tab; add them in the app settings.
