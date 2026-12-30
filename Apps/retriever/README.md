---
site: https://github.com/xinua/retriever
source: https://github.com/xinua/retriever
screenshots: [Downloads, Subscriptions]
keywords: [yt-dlp, YouTube downloader, video downloader, MeTube, playlists, channels, archive]
variables:
  - name: MAX_MANUAL_ITEMS
    group: Downloads
    default: "500"
    description: >-
      How many videos one pasted channel or playlist can queue.
  - name: PIN
    group: Privacy
    default: ""
    description: >-
      A word that lists the hidden records when typed in the
      search.
  - name: VERSION_CHECK_ENABLED
    group: Updates
    default: "true"
    description: >-
      Set false to never look for a new release.
---

# Retriever

Retriever is a web page for yt-dlp. Paste a link to a video, a playlist or a whole channel and it saves it to your server, with ffmpeg and yt-dlp already inside. Subscribe to channels so new videos come by themselves, and get word through a webhook or Telegram.

## Features

- Paste a link to save a video, playlist or channel
- yt-dlp and ffmpeg built in
- Channel subscriptions that check for new videos
- Pick the format, quality and video or audio only
- A library of everything you saved
- Webhook and Telegram notices

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8660 in your browser.
2. Paste a link and press download. Files go to /DATA/Downloads/Retriever.

## Before you install

There is no sign-in. Keep it on your home network or put it behind a reverse proxy with a login. Only save videos you have the right to keep. More settings are in the Variables tab; add them in the app settings.
