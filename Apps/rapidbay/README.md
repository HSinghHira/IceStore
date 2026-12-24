---
source: https://github.com/hauxir/rapidbay
keywords: [torrent, streaming, magnet links, video player, chromecast, kodi, subtitles, Popcorn Time, Stremio]
services:
  - { name: RapidBay, path: /, icon: globe }
  - { name: Register magnet handler, path: /registerHandler, icon: plug }
variables:
  - name: JACKETT_HOST
    group: Search
    default: ""
    description: >-
      Address of your Jackett, like http://192.168.1.20:9117. Use it instead of
      or together with Prowlarr; results are merged.
  - name: JACKETT_API_KEY
    group: Search
    default: ""
    description: >-
      Jackett API key, shown at the top of Jackett's page.
  - name: PASSWORD
    group: Access
    default: ""
    description: >-
      Ask for this password before anyone can use RapidBay. Use letters in it,
      not only numbers.
  - name: SUBTITLE_LANGUAGES
    group: Subtitles
    default: "['en']"
    description: >-
      Subtitle languages to fetch, written as a list, like ['en', 'de', 'es'].
  - name: OPENSUBTITLES_USERNAME
    group: Subtitles
    default: ""
    description: >-
      Your OpenSubtitles user name, for more subtitles.
  - name: OPENSUBTITLES_PASSWORD
    group: Subtitles
    default: ""
    description: >-
      Your OpenSubtitles password.
  - name: RD_TOKEN
    group: Debrid cache
    default: ""
    description: >-
      Real-Debrid API token, from https://real-debrid.com/apitoken, for faster downloads.
  - name: TB_TOKEN
    group: Debrid cache
    default: ""
    description: >-
      TorBox API key, for faster downloads.
  - name: TORRENT_DOWNLOAD_LIMIT
    group: Torrents
    default: "-1"
    description: >-
      Download speed limit in bytes per second. -1 means no limit.
  - name: TORRENT_UPLOAD_LIMIT
    group: Torrents
    default: "-1"
    description: >-
      Upload speed limit in bytes per second. -1 means no limit.
  - name: MAX_TORRENT_AGE_HOURS
    group: Torrents
    default: "10"
    description: >-
      Hours before an unused torrent and its files are deleted.
  - name: MAX_OUTPUT_FILE_AGE
    group: Torrents
    default: "10"
    description: >-
      Hours before a converted video is deleted.
  - name: CONVERT_VIDEO
    group: Video
    default: "True"
    description: >-
      Set to False to play files as they are, without converting the video.
  - name: MAX_PARALLEL_CONVERSIONS
    group: Video
    default: "2"
    description: >-
      How many videos are converted at the same time.
  - name: HLS_STREAMING
    group: Video
    default: "False"
    description: >-
      Set to True to start playing while the file is still downloading.
  - name: AUTO_PLAY_NEXT_FILE
    group: Video
    default: "True"
    description: >-
      Set to False to stop playing the next episode on its own.
---

# RapidBay

RapidBay is a torrent client made for watching. Search through your Prowlarr or Jackett indexers, pick one video file, and RapidBay downloads it, converts it and adds subtitles so it plays in any browser or on a TV. It cleans up old files by itself.

## Features

- Search with Prowlarr and/or Jackett, or paste a magnet link
- Downloads only the file you pick
- Converts video and audio so every browser, Chromecast and Apple TV can play it
- Fetches subtitles in the languages you choose
- Kodi add-on, optional password and Real-Debrid or TorBox cache

## How to use

1. Set `PROWLARR_HOST` and `PROWLARR_API_KEY` (or the Jackett ones) in the app settings.
2. Open RapidBay and search, or paste a magnet link.
3. Pick a video file, wait for it to get ready and press play.

## Before you install

**RapidBay needs Prowlarr or Jackett for search.** Install one first, add indexers, then set `PROWLARR_HOST` (like `http://192.168.1.20:9696`) and `PROWLARR_API_KEY`, or `JACKETT_HOST` and `JACKETT_API_KEY`. Without them you can still paste magnet links. Anyone on your network can use RapidBay unless you add the `PASSWORD` setting. Upstream publishes only a `latest` image, for amd64 (x86) only. Only download what you are allowed to. More settings are in the Variables tab and are added in the app settings.
