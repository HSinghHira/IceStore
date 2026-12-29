---
site: https://github.com/arabcoders/ytptube
source: https://github.com/arabcoders/ytptube
screenshots: [History, Queue]
keywords: [ytptube, yt-dlp, youtube downloader, video downloader, playlists, metube]
variables:
  - name: YTP_AUTH_USERNAME
    group: Login
    default: ""
    description: >-
      A username for the web page.
  - name: YTP_AUTH_PASSWORD
    group: Login
    default: ""
    description: >-
      Its password.
  - name: YTP_MAX_WORKERS
    group: Downloads
    default: "1"
    description: >-
      How many downloads run at once.
---

# YTPTube

YTPTube is a web page for yt-dlp. Queue downloads of videos, playlists and channels from YouTube and many other sites, watch progress, schedule tasks and play downloaded files in the browser.

## Features

- Queue downloads with yt-dlp
- Playlists, channels and live streams
- Scheduled tasks and presets
- Built-in player
- Notifications and a browser extension

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8196.
2. Paste a link and add it to the queue.
3. Files land in /DATA/Media/YTPTube.

## Before you install

Start the installation. It is ready in a few seconds. Downloads go to /DATA/Media/YTPTube. There is no login by default. Set YTP_AUTH_USERNAME and YTP_AUTH_PASSWORD to ask for one.
