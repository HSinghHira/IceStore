---
site: https://github.com/neosy/elengrab
source: https://github.com/neosy/elengrab
screenshots: [Home]
keywords: [youtube, video downloader, yt-dlp, media, tiktok, instagram, audio, MeTube]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ELENGRAB_DOWNLOAD_WORKERS
    group: Downloads
    default: "3"
    description: >-
      How many downloads run at the same time.
  - name: ELENGRAB_BASE_URL
    group: Web
    default: ""
    description: >-
      The address of Elengrab, used for short links, like
      http://[ZIMAOS-IP-ADDRESS]:7381.
  - name: ELENGRAB_ALLOW_COOKIES
    group: Downloads
    default: "false"
    description: >-
      true uses the cookie files in the cookies folder.
  - name: ELENGRAB_LOG_LEVEL
    group: Logs
    default: "warn"
    description: >-
      debug, info, warn or error.
---

# Elengrab

Elengrab downloads video and audio from YouTube, Instagram, TikTok, Twitch and more than a thousand other sites, then lets you watch them in a YouTube-like page in your browser. It uses yt-dlp and ffmpeg.

## Features

- Downloads from more than 1,000 sites with yt-dlp
- Pick the format and quality
- Playlists and lists, with item picking
- A YouTube-like player with thumbnails and previews
- Grid view and a page made for phones
- Short links to share

## How to use

1. Open Elengrab from the your dashboard.
2. Paste a video address.
3. Pick the quality, download, and watch.

## Before you install

Nothing needs to be set. In the default public mode anyone on your network can download and watch; keep it on your home network. Downloads go to `/DATA/Downloads/Elengrab`. amd64 only.
