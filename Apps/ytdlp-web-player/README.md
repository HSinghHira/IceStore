---
source: https://github.com/Matszwe02/ytdlp_web_player
screenshots: [Home, Player, Phone view, Video page]
keywords: [yt-dlp, YouTube, video player, SponsorBlock, downloader, ad-free, Invidious, streaming]
variables:
  - name: AUTOSKIP_SB_SEGMENTS
    group: Playback
    default: ""
    description: >-
      SponsorBlock segments to skip, like
      sponsor,selfpromo,intro,outro.
  - name: AUTOPLAY
    group: Playback
    default: "false"
    description: >-
      Start playing by itself.
  - name: AUTO_BG_PLAYBACK
    group: Playback
    default: "true"
    description: >-
      Keep playing after you leave the page or lock the phone.
  - name: DISABLE_TRANSCODING
    group: Performance
    default: "false"
    description: >-
      Turn off transcoding on slow machines.
  - name: MAX_PROCESSES
    group: Performance
    default: "5"
    description: >-
      How many FFmpeg and yt-dlp jobs may run at once.
  - name: MAX_VIDEO_DURATION
    group: Limits
    default: "36000"
    description: >-
      The longest video allowed, in seconds.
  - name: PROXIES
    group: Network
    default: "local"
    description: >-
      Proxies to try, like local,http://127.0.0.1:8888.
  - name: APP_TITLE
    group: Look
    default: "YT-DLP Player"
    description: >-
      The page title.
  - name: THEME_COLOR
    group: Look
    default: "#ff7300"
    description: >-
      The theme colour.
---

# YT-DLP Web Player

YT-DLP Web Player plays videos from YouTube and the many other sites yt-dlp supports in a simple, ad-free player in your browser. Paste a link, pick the quality, skip sponsor segments with SponsorBlock, keep audio playing in the background on your phone, and download the video if you want. Fetched videos are cleaned up after a while.

## Features

- Plays links from sites yt-dlp supports
- Quality picker up to 4K
- SponsorBlock segment skipping
- Background playback on phones
- Download the video or audio
- Live streams

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8727.
2. Paste a video link.
3. Press play.

## Before you install

It has no sign-in and fetches any link for whoever opens it. Keep it on your home network. More settings are in the Variables tab; add them in the app settings.
