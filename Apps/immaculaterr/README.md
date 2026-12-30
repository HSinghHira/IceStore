---
source: https://github.com/ohmzi/Immaculaterr
screenshots: [Task manager, Observatory, Command center, Cutting room]
keywords: [Plex, collections, recommendations, Radarr, Sonarr, Kometa, arr, media automation]
variables:
  - name: APP_MASTER_KEY
    group: Security
    default: ""
    description: >-
      Your own key for saved API keys. Leave it empty and
      Immaculaterr makes one in the data folder.
  - name: TRUST_PROXY
    group: Network
    default: "1"
    description: >-
      Set to 1 when Immaculaterr runs behind a reverse proxy.
  - name: APP_BASE_PATH
    group: Network
    default: ""
    description: >-
      A sub-path like /immaculaterr when a reverse proxy serves it
      there.
  - name: UPDATE_CHECK_ENABLED
    group: Updates
    default: "true"
    description: >-
      Set to false to stop the update check.
---

# Immaculaterr

Immaculaterr keeps your Plex home screen fresh. It builds recommendation collections from what you watch, pins and unpins collections by time of day, sends recommended films and series to Radarr and Sonarr, and cleans up media nobody will watch. Its Observatory lets you swipe through suggestions before they are sent.

## Features

- Recommendation collections from your watch history
- Pins and unpins Plex collections on a schedule
- Sends picks to Radarr and Sonarr
- Swipe deck to approve or skip suggestions
- Cleanup wizard for media nobody watches
- Task manager with automatic jobs

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8699 and make your admin account.
2. Connect Plex, then Radarr, Sonarr and TMDB in the setup steps.
3. Pick which collections to build and when they should run.

## Before you install

Immaculaterr makes its own master key on the first start and keeps it in the data folder. More settings are in the Variables tab; add them in the app settings.
