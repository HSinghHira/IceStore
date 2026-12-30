---
source: https://github.com/cenodude/CrossWatch
screenshots: [Main, Media hub, Editor]
keywords: [Plex, Jellyfin, Emby, Trakt, watch history, sync, scrobble, SIMKL]
variables:
  - name: APP_UID
    group: Files
    default: "1000"
    description: >-
      The user id CrossWatch runs as.
  - name: APP_GID
    group: Files
    default: "1000"
    description: >-
      The group id CrossWatch runs as.
---

# CrossWatch

CrossWatch syncs what you watch between your media servers and tracking services. Connect Plex, Jellyfin, Emby, Trakt, SIMKL and others, pair them up, and it copies watched status, ratings, watchlists and play progress on a schedule or in real time. It can also scrobble while you watch.

## Features

- Sync between Plex, Jellyfin, Emby and tracking services
- Watched history, ratings, watchlists and progress
- Scheduled and real-time sync
- Live scrobbling and webhooks
- Profiles for each person
- Snapshots before big changes

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8731.
2. Connect your media servers and tracking accounts.
3. Make a sync pair and run it.

## Before you install

A login is optional. Turn it on in the settings if others can reach the page. More settings are in the Variables tab; add them in the app settings.
