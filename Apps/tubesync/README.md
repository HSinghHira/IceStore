---
source: https://github.com/meeb/tubesync
keywords: [youtube, youtube downloader, channels, playlists, media server, plex]
screenshots: [Dashboard, Media, Source, Media item]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: HTTP_USER
    group: Sign-in
    default: ""
    description: >-
      A user name for a simple password prompt. Set it with
      HTTP_PASS.
  - name: HTTP_PASS
    group: Sign-in
    default: ""
    description: >-
      The password for that prompt.
  - name: TUBESYNC_WORKERS
    group: Downloads
    default: "1"
    description: >-
      How many downloads run at once. More than 2 can get you rate
      limited by YouTube.
  - name: TUBESYNC_VIDEO_HEIGHT_CUTOFF
    group: Downloads
    default: "240"
    description: >-
      Skip videos smaller than this many pixels high.
  - name: TUBESYNC_DIRECTORY_PREFIX
    group: Downloads
    default: "True"
    description: >-
      Put video and audio sources in video/ and audio/ folders.
  - name: TUBESYNC_RENAME_ALL_SOURCES
    group: Downloads
    default: "False"
    description: >-
      Rename files when you change a source's name format.
  - name: TUBESYNC_RESET_DOWNLOAD_DIR
    group: Downloads
    default: "True"
    description: >-
      Give the downloads folder to PUID and PGID on every start.
  - name: TUBESYNC_HOSTS
    group: Advanced
    default: "*"
    description: >-
      Host names TubeSync answers to.
  - name: DJANGO_URL_PREFIX
    group: Advanced
    default: ""
    description: >-
      Serve TubeSync under a path, like /tubesync/, behind a reverse
      proxy.
  - name: GUNICORN_WORKERS
    group: Advanced
    default: "3"
    description: >-
      Web server workers.
  - name: TUBESYNC_DEBUG
    group: Advanced
    default: "False"
    description: >-
      Set True for more logging.
  - name: DATABASE_CONNECTION
    group: Advanced
    default: ""
    description: >-
      An outside PostgreSQL or MySQL database, like
      postgresql://user:pass@host:5432/tubesync. Empty uses the
      built-in SQLite.
  - name: DJANGO_SECRET_KEY
    group: Advanced
    default: ""
    description: >-
      Empty uses the one made on first start (in
      /config/.secret_key).
---

# TubeSync

TubeSync is a PVR for YouTube. Add channels and playlists, and it downloads new videos as they come out, in the quality you choose, with thumbnails and metadata that Jellyfin, Plex and Kodi understand. It can also tell your media server to refresh when something new arrives.

## Features

- Sync YouTube channels and playlists on a schedule
- Pick resolution, codecs, audio only and file names
- NFO files and thumbnails for Jellyfin, Kodi and Plex
- Skip shorts, live streams or videos by age and title
- Refresh Jellyfin or Plex when new videos land

## How to use

1. Open TubeSync and add a channel or playlist as a source.
2. Pick the quality and how often to check.
3. Point Jellyfin or Plex at /DATA/Media/YouTube.

## Before you install

TubeSync has no password at first. Add HTTP_USER and HTTP_PASS in the app settings if others use your network.

Videos go to /DATA/Media/YouTube. Downloading whole channels takes a lot of disk space; YouTube may also slow you down if you add many sources at once.
