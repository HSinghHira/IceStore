---
site: https://github.com/EgalitarianMonkey/hometube
source: https://github.com/EgalitarianMonkey/hometube
screenshots: [Download]
keywords: [youtube, video downloader, yt-dlp, jellyfin, plex, media, playlists]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: UI_LANGUAGE
    group: Languages
    default: "en"
    description: >-
      The language of the page, like en or fr.
  - name: LANGUAGE_PRIMARY
    group: Languages
    default: "en"
    description: >-
      The audio language you want first, like en or fr.
  - name: LANGUAGES_SECONDARIES
    group: Languages
    default: ""
    description: >-
      Other audio languages, comma separated.
  - name: LANGUAGE_PRIMARY_INCLUDE_SUBTITLES
    group: Languages
    default: "true"
    description: >-
      Get subtitles in your first language.
  - name: VO_FIRST
    group: Languages
    default: "true"
    description: >-
      Prefer the original voice before your language.
  - name: YTDLP_CUSTOM_ARGS
    group: yt-dlp
    default: ""
    description: >-
      Extra yt-dlp options from the allowed list, like --max-filesize
      100M.
---

# HomeTube

HomeTube downloads videos with yt-dlp and files them neatly for Jellyfin, Plex or Emby. Paste a link, pick the quality and the folder, and the video lands in your library with the right name, subtitles and cover.

## Features

- Paste a link from YouTube and many other sites
- Pick quality, audio language and subtitles
- Cut out parts with SponsorBlock or by time
- Whole playlists into one folder
- Names and folders ready for Jellyfin and Plex
- Cookies support for videos that need a sign-in

## How to use

1. Open HomeTube from the your dashboard.
2. Paste a video link and pick a folder.
3. Find the video in /DATA/Media/Videos/HomeTube.

## Before you install

Nothing needs to be set. Videos land in `/DATA/Media/Videos/HomeTube`; add that folder to Jellyfin, Plex or Emby. HomeTube has no sign-in, so keep it on your home network. For videos that need a sign-in, put a cookies file at `/DATA/AppData/hometube/config/youtube_cookies.txt`.
