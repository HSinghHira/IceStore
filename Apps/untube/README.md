---
source: https://github.com/tomfriart/untube
screenshots: [Dashboard, Player, Films]
keywords: [YouTube, yt-dlp, subscriptions, video downloader, Tube Archivist, Pinchflat, feed]
variables:
  - name: UNTube_API_KEY
    group: Security
    default: ""
    description: >-
      An API key for the UnTube API. Set it if UnTube can be
      reached from outside your home.
  - name: UNTube_WEB_USER
    group: Security
    default: ""
    description: >-
      An extra HTTP sign-in name in front of the whole site.
  - name: UNTube_WEB_PASSWORD
    group: Security
    default: ""
    description: >-
      The password for UNTube_WEB_USER.
  - name: UNTube_CORS_ORIGINS
    group: Network
    default: ""
    description: >-
      Browser origins allowed to call the API, comma separated.
  - name: UNTube_YTDLP_VERSION
    group: Downloads
    default: ""
    description: >-
      A fixed yt-dlp version to use.
  - name: UNTube_YTDLP_AUTOUPDATE
    group: Downloads
    default: "1"
    description: >-
      Set to 0 to stop updating yt-dlp at start.
  - name: UNTube_METRICS
    group: Monitoring
    default: "0"
    description: >-
      Set to 1 for Prometheus metrics at /metrics.
---

# UnTube

UnTube downloads the new videos of the YouTube channels you follow and shows them in a quiet feed with no suggestions or ads. Watch them in its player with chapters, keep your place across devices, and install it as an app on a phone or tablet. A Cinema tab also plays your own films and series.

## Features

- Downloads new videos from the channels you follow
- Calm feed with no suggestions
- Player with chapters, storyboards and resume
- Cinema tab for your own films and series
- Command palette, light and dark themes
- Works as an app on phones and tablets

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8700 and make the first admin account.
2. Add a channel or a single video with its link.
3. New videos show up in your feed as they download.

## Before you install

Videos are saved in /DATA/Media/YouTube. UnTube updates yt-dlp by itself when it starts. More settings are in the Variables tab; add them in the app settings.
