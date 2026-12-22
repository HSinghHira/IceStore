---
screenshots: [Status page, Movie playable in Jellyfin]
site: https://github.com/Headstarr/Headstarr
source: https://github.com/Headstarr/Headstarr
keywords: [jellyfin, streaming, downloads, sequential download, radarr, sonarr, qbittorrent, media server, watch while downloading]
variables:
  - name: JELLYFIN_URL
    group: Addresses
    default: http://host.docker.internal:6798
    description: >-
      Where Headstarr reaches Jellyfin. The default is the IceStore Jellyfin
      app on this ZimaOS box.
  - name: RADARR_URL
    group: Addresses
    default: http://host.docker.internal:6828
    description: >-
      Where Headstarr reaches Radarr. The default is the IceStore Radarr app
      on this ZimaOS box.
  - name: SONARR_URL
    group: Addresses
    default: http://host.docker.internal:6827
    description: >-
      Where Headstarr reaches Sonarr. The default is the IceStore Sonarr app
      on this ZimaOS box.
  - name: QBITTORRENT_URL
    group: Addresses
    default: http://host.docker.internal:6805
    description: >-
      Where Headstarr reaches the qBittorrent web UI. The default is the
      IceStore qBittorrent app on this ZimaOS box.
  - name: RADARR_CATEGORY
    group: Radarr and Sonarr
    default: radarr
    description: >-
      The qBittorrent category Radarr uses for its downloads (Radarr,
      Settings, Download Clients).
  - name: SONARR_CATEGORY
    group: Radarr and Sonarr
    default: tv-sonarr
    description: >-
      The qBittorrent category Sonarr uses for its downloads (Sonarr,
      Settings, Download Clients).
  - name: EARLY_IMPORT_PACKS
    group: Radarr and Sonarr
    default: "true"
    description: >-
      Set to false so episodes from season packs wait for the whole pack
      before they are imported.
  - name: QBITTORRENT_PATH_FROM
    group: Folders
    default: /downloads
    description: >-
      The downloads folder as qBittorrent sees it. The IceStore qBittorrent
      app uses /downloads.
  - name: QBITTORRENT_PATH_TO
    group: Folders
    default: /DATA/Downloads
    description: >-
      The same folder as Headstarr sees it.
  - name: PLACEHOLDER_DIR
    group: Folders
    default: /DATA/Media/Headstarr
    description: >-
      The folder for the Downloading library. Headstarr writes small
      placeholder files here; Jellyfin reads it.
  - name: JELLYFIN_PLACEHOLDER_DIR
    group: Folders
    default: ""
    description: >-
      The same folder as Jellyfin sees it, if Jellyfin mounts it at another
      path. Empty means the same path.
  - name: RADARR_PATH_FROM
    group: Folders
    default: ""
    description: >-
      A folder as Headstarr sees it that Radarr sees at another path. Use
      with RADARR_PATH_TO. Not needed with the IceStore apps.
  - name: RADARR_PATH_TO
    group: Folders
    default: ""
    description: >-
      The same folder as Radarr sees it.
  - name: SONARR_PATH_FROM
    group: Folders
    default: ""
    description: >-
      A folder as Headstarr sees it that Sonarr sees at another path. Use
      with SONARR_PATH_TO. Not needed with the IceStore apps.
  - name: SONARR_PATH_TO
    group: Folders
    default: ""
    description: >-
      The same folder as Sonarr sees it.
  - name: JELLYFIN_LIBRARY_NAME
    group: Jellyfin
    default: Downloading
    description: >-
      The name of the library Headstarr makes in Jellyfin.
  - name: SHOW_COUNT_IN_NAME
    group: Jellyfin
    default: "true"
    description: >-
      Set to false to drop the count from the library name, like
      "Downloading (2)".
  - name: MANAGE_ORDERING
    group: qBittorrent
    default: "true"
    description: >-
      Set to false so Headstarr doesn't turn on sequential download and
      first and last pieces first for Radarr and Sonarr torrents.
  - name: SAFETY_FACTOR
    group: Playback
    default: "0.75"
    description: >-
      Start only when the rest of the file should arrive within this part of
      its running time. Lower waits longer but buffers less.
  - name: MIN_BUFFER_MB
    group: Playback
    default: "64"
    description: >-
      Never start with less than this many MB from the start of the file.
  - name: SPEED_WINDOW_SECONDS
    group: Playback
    default: "120"
    description: >-
      The download speed is averaged over this many seconds before it is
      trusted.
  - name: STATUS_PAGE
    group: Status page
    default: "on"
    description: >-
      on (your whole network), localhost (this box only) or off. Playback
      links work either way.
  - name: STATUS_PASSWORD
    group: Status page
    default: ""
    description: >-
      A password for the status page; the browser asks for it (any user
      name). Playback links never need it.
  - name: POLL_SECONDS
    group: Status page
    default: "10"
    description: >-
      How often, in seconds, Headstarr checks the downloads.
  - name: LOG_LEVEL
    group: Status page
    default: info
    description: >-
      How much the log says: debug, info, warn or error.
---

# Headstarr

Headstarr lets you start watching a movie or episode in Jellyfin while it is still downloading. It sits next to Radarr, Sonarr, qBittorrent and Jellyfin. When a download has gone far enough that the rest will arrive before you get there, it appears in a *Downloading* library in every Jellyfin app (web, desktop, Android TV, Streamyfin). When the download finishes and Radarr or Sonarr import it, the early entry is swapped for the real one and your watch position carries over.

## Features

- Watch movies and episodes in Jellyfin while they download
- Plays only the pieces that are really downloaded; if playback catches up, the player buffers instead of failing
- Turns on sequential download and first and last pieces first in qBittorrent for Radarr and Sonarr torrents
- Imports finished episodes from season packs right away, without waiting for the whole season
- Keeps each user's watch position when the real file arrives
- No Jellyfin plugin and no changes to your existing libraries
- A live status page with every download and when it becomes playable

## How to use

1. Install Jellyfin, qBittorrent and Radarr or Sonarr first.
2. In Headstarr's app settings, set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7337` with your ZimaOS IP, and paste your Jellyfin API key and your Radarr and/or Sonarr API keys.
3. Request a movie or episode in Radarr or Sonarr as usual.
4. Open Jellyfin: the title shows up in the *Downloading* library once it can play through. Press play.
5. Open `http://[ZIMAOS-IP-ADDRESS]:7337` to see every download and when it becomes playable.

## Before you install

**Set `PUBLIC_URL` first**: Jellyfin apps on your TV and phone play straight from Headstarr, so it must be `http://[ZIMAOS-IP-ADDRESS]:7337` with your real ZimaOS IP, not localhost. Until `PUBLIC_URL`, the Jellyfin API key (Jellyfin, Dashboard, API Keys) and at least one Radarr or Sonarr API key (Settings, General) are set, Headstarr's page only lists what is missing. Also type your qBittorrent web UI user name and password.

The defaults point at the IceStore apps on the same box: Jellyfin on port 6798, Radarr on 6828, Sonarr on 6827 and qBittorrent on 6805, with downloads in `/DATA/Downloads` (qBittorrent's `/downloads`). Headstarr writes the *Downloading* library to `/DATA/Media/Headstarr` and makes the library in Jellyfin itself. If you use other apps or ports, change the addresses, the categories and the folder mappings in the app settings (the Variables tab lists them). The settings are written to `headstarr.config.json` in the app's config folder on every start; if you write that file yourself and drop its `"_icestore": true` line, Headstarr uses your file instead.

Only torrents in qBittorrent work: Usenet downloads exist only after unpacking. Seeking past the downloaded part waits for the download. Keep port 7337 on your home network; don't open it to the internet.
