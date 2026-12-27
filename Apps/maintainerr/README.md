---
site: https://maintainerr.info
source: https://github.com/Maintainerr/Maintainerr
screenshots: [Collections, Rules, Overlays, Calendar]
keywords: [plex, jellyfin, emby, sonarr, radarr, media cleanup, library, disk space, tautulli]
variables:
  - name: TELEMETRY
    group: Server
    default: "on"
    description: >-
      Set to off to stop the anonymous weekly usage report.
  - name: GITHUB_TOKEN
    group: Server
    default: ""
    description: >-
      A GitHub token for more update checks per hour.
  - name: SPORTARR_NET
    group: Features
    default: "off"
    description: >-
      Set to on to read Sportarr league artwork from sportarr.net.
---

# Maintainerr

Maintainerr keeps your media library tidy. Make rules like "movies nobody watched in a year" from Plex or Jellyfin, Sonarr, Radarr, Seerr and Tautulli data. Matching items go into a collection everyone can see, and after a few days they are removed from Sonarr and Radarr and their files deleted.

## Features

- Rules built from Plex, Jellyfin or Emby, Sonarr, Radarr, Seerr and Tautulli data
- Leaving-soon collections shown on the home screen of your media server
- Overlays on posters with the days left
- Removes items through Sonarr and Radarr, and clears their Seerr requests
- Exclusions for things you want to keep
- Calendar of upcoming removals and storage use per library

## How to use

1. Open Maintainerr from the your dashboard.
2. Under Settings, connect your Plex or Jellyfin server, then Sonarr, Radarr and the others you use.
3. Make a rule under Rules, and check the collection it makes before it removes anything.

## Before you install

There is no login: anyone on your network can open Maintainerr, so keep it off the internet. Connect Plex, Jellyfin or Emby and Sonarr, Radarr, Seerr or Tautulli under Settings, typing their addresses with your ZimaOS IP, not localhost. Rules really delete files after their waiting time, so check a rule's collection first. The leftover-folder cleanup needs your media folder mounted at the same path Sonarr and Radarr use; add that folder in the app settings if you want it. The app starts in about half a minute.
