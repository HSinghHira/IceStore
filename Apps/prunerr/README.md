---
source: https://github.com/helliott20/prunerr
keywords: [cleanup, disk space, Plex, Jellyfin, Emby, Sonarr, Radarr, Maintainerr]
variables:
  - name: PRUNERR_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The password. Also how you reset a forgotten one.
  - name: PRUNERR_ASK_PASSWORD
    group: Sign-in
    default: "outside"
    description: >-
      outside asks only people outside your network; everywhere
      asks every browser.
  - name: PRUNERR_LOCAL_NETWORKS
    group: Sign-in
    default: "private"
    description: >-
      Networks that count as yours, like 192.168.1.0/24.
  - name: TELEMETRY_ENABLED
    group: Other
    default: "true"
    description: >-
      Send an anonymous daily install count. Set false to stop it.
---

# Prunerr

Prunerr cleans up your media library. It reads watch history from Plex, Jellyfin or Emby, Tautulli and your Sonarr and Radarr, and finds what nobody watches by rules you set. Items go to a queue with a grace period first, so you can save anything before it is deleted, and you get a report of the space you got back.

## Features

- Rules on age, watch history, size and ratings
- Plex, Jellyfin, Emby, Sonarr and Radarr
- Deletion queue with a grace period
- Collections and items you can protect
- Space saved stats
- Password for people outside your network

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8734.
2. Connect your media server and Sonarr and Radarr.
3. Make a rule and check the queue before anything is deleted.

## Before you install

Prunerr deletes media for real once the grace period ends. Check your rules on the queue first. More settings are in the Variables tab; add them in the app settings.
