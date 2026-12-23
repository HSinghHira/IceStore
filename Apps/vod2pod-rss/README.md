---
site: https://github.com/madiele/vod2pod-rss
source: https://github.com/madiele/vod2pod-rss
screenshots: [Make a podcast feed]
keywords: [podcast, rss, youtube, twitch, peertube, audio, mp3]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TWITCH_SECRET
    group: Twitch
    default: ""
    description: >-
      Your Twitch app secret, for Twitch channels.
  - name: TWITCH_CLIENT_ID
    group: Twitch
    default: ""
    description: >-
      Your Twitch app client ID.
  - name: TRANSCODE
    group: Audio
    default: "true"
    description: >-
      false makes only the feeds, with no MP3 transcoding.
  - name: MP3_BITRATE
    group: Audio
    default: "192"
    description: >-
      The MP3 bitrate in kilobits.
  - name: SUBFOLDER
    group: Web
    default: "/"
    description: >-
      The root path, for a reverse proxy.
  - name: VALID_URL_DOMAINS
    group: Feeds
    default: ""
    description: >-
      Other sites whose RSS feeds may be turned into podcasts, split by
      commas. Empty turns that off.
  - name: VALID_URL_TARGETS
    group: Feeds
    default: ""
    description: >-
      Exact feed addresses on your own network that are allowed, split by
      commas.
  - name: CACHE_TTL
    group: Feeds
    default: "600"
    description: >-
      Seconds a feed stays in the cache.
  - name: YOUTUBE_YT_DLP_GET_URL_EXTRA_ARGS
    group: YouTube
    default: ""
    description: >-
      More yt-dlp arguments as a JSON list, like a proxy.
  - name: RUST_LOG
    group: Logs
    default: "INFO"
    description: >-
      DEBUG for more detail in the log.
---

# vod2pod-rss

vod2pod-rss makes a podcast feed from a YouTube channel or playlist, a Twitch channel or a PeerTube channel. Add the feed to your podcast app and listen to the videos as audio, turned into MP3 on the fly.

## Features

- Podcast feeds from YouTube channels and playlists
- Twitch and PeerTube channels too
- Audio turned into MP3 while you listen
- Works with any podcast app
- Choose the MP3 bitrate
- Turn the transcoding off to only make feeds

## How to use

1. Open vod2pod-rss.
2. Paste a YouTube or Twitch channel link and click Generate RSS.
3. Copy the feed address into your podcast app.

## Before you install

vod2pod-rss has no sign-in: anyone who can reach the port can make feeds. This build runs vod2pod-rss and its Redis cache in one container.
