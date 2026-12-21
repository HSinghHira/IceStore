---
screenshots: [Channels, TV guide, Channel settings]
site: https://tunarr.com/
keywords: [live tv, tv channels, iptv, plex, jellyfin, emby, PseudoTV]
services:
  - { name: Tunarr, path: /, icon: monitor }
  - { name: Channel list (M3U), path: /api/channels.m3u, icon: file-code }
  - { name: TV guide (XMLTV), path: /api/xmltv.xml, icon: table }
variables:
  - name: TUNARR_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      How much Tunarr writes to its log: trace, debug, info, warn, error,
      fatal or silent. It overrides the log level set in the app.
  - name: TUNARR_SLOW_QUERY_THRESHOLD_MS
    group: Logs
    default: "500"
    description: >-
      Logs a warning for each database query that takes at least this many
      milliseconds. Set to 0 to turn the warnings off.
  - name: TUNARR_EVENT_LOOP_STALL_THRESHOLD_MS
    group: Logs
    default: "1000"
    description: >-
      Logs a warning each time the server is blocked for this many
      milliseconds or longer. Set to 0 to turn the warnings off.
  - name: TUNARR_SERVER_TRUST_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true when Tunarr is behind a reverse proxy, so it trusts the
      proxy's forwarded address headers.
  - name: TUNARR_CORS_ORIGINS
    group: Server
    default: ""
    description: >-
      Comma-separated browser origins allowed to call the Tunarr API from
      another site, like https://tunarr.example.com. Leave it out for the
      normal same-site web app.
  - name: TUNARR_PROXY_ARTWORK
    group: Server
    default: "false"
    description: >-
      Set to true so posters and artwork go through Tunarr instead of
      straight from your media server. Use it when apps can't reach the
      media server themselves.
  - name: TUNARR_SESSION_CLEANUP_DELAY_SECONDS
    group: Streaming
    default: "15"
    description: >-
      Seconds to wait after the last viewer leaves before a channel's video
      conversion is stopped.
  - name: TUNARR_SESSION_STALENESS_MS
    group: Streaming
    default: "60000"
    description: >-
      Milliseconds an HLS viewer can go without asking for video before
      Tunarr treats it as gone. Raise it if a player drops out during long
      pauses.
  - name: TUNARR_TONEMAP_ENABLED
    group: Transcoding
    default: "false"
    description: >-
      Set to true to turn on the experimental HDR to SDR tone mapping, so
      HDR shows look right on normal screens.
  - name: TUNARR_DISABLE_VULKAN
    group: Transcoding
    default: "false"
    description: >-
      Set to true to stop using Vulkan for tone mapping on NVIDIA and fall
      back to the CPU.
  - name: TUNARR_DISABLE_VAAPI_PAD
    group: Transcoding
    default: "false"
    description: >-
      Set to true to pad video on the CPU instead of the GPU with VAAPI, if
      hardware padding shows glitches.
  - name: TUNARR_ERSATZTV_NEXT_ENABLED
    group: Transcoding
    default: "false"
    description: >-
      Set to true to stream HLS and MPEG-TS channels with the experimental
      ErsatzTV next engine instead of Tunarr's own.
  - name: TUNARR_SEARCH_MAX_MEMORY
    group: Search
    default: ""
    description: >-
      Most memory the built-in search may use while indexing, like 1024Mb or
      2Gb. Leave it out for no limit.
  - name: TUNARR_SEARCH_MAX_INDEXING_THREADS
    group: Search
    default: ""
    description: >-
      Most CPU threads the built-in search may use while indexing. Leave it
      out to use every core.
  - name: TUNARR_SEARCH_REDUCE_INDEXER_MEMORY_USAGE
    group: Search
    default: "true"
    description: >-
      Set to false to let search indexing use more memory, which can make it
      faster.
  - name: TUNARR_DISABLE_SEARCH_SNAPSHOT_IN_BACKUP
    group: Search
    default: "false"
    description: >-
      Set to true to leave the search index out of backups. It is rebuilt
      after a restore.
  - name: TUNARR_USE_WORKER_POOL
    group: Performance
    default: "true"
    description: >-
      Set to false to run background jobs, like building schedules, on the
      main thread instead of worker threads.
  - name: TUNARR_WORKER_POOL_SIZE
    group: Performance
    default: ""
    description: >-
      How many worker threads to use for background jobs. Leave it out for
      the number of CPUs, at most 4.
---

# Tunarr

Tunarr makes your own live TV channels out of the movies and shows you already have. Pick what plays and when, and watch it like cable TV in Plex, Jellyfin, Emby or any IPTV app, with a full TV guide.

## Features

- Channels built from Plex, Jellyfin, Emby or local folders
- Schedules by time slot, random slots, or a simple ordered list
- Filler between shows: commercials, trailers, music videos
- Works as an HDHomeRun tuner in Plex, Jellyfin and Emby
- M3U channel list and XMLTV guide for any IPTV app
- Watermarks, channel logos and on-the-fly video conversion

## How to use

1. Open Tunarr from your dashboard.
2. Under Settings, add your Plex, Jellyfin or Emby server, or a local folder under /DATA.
3. Make a channel and add shows or movies to it.
4. In Plex, Jellyfin or Emby, add an HDHomeRun tuner at `http://[ZIMAOS-IP-ADDRESS]:7146` and the guide at `http://[ZIMAOS-IP-ADDRESS]:7146/api/xmltv.xml`.

## Before you install

Nothing needs to be set first. Tunarr has no login, so keep it on your home network. Your ZimaOS storage is shared at `/DATA`, so local libraries can point at folders like `/DATA/Media/Shows`. IPTV apps use `http://[ZIMAOS-IP-ADDRESS]:7146/api/channels.m3u` for channels and `http://[ZIMAOS-IP-ADDRESS]:7146/api/xmltv.xml` for the guide. The image is amd64 only, and hardware transcoding is not set up, so video that needs converting uses the CPU. More settings (logs, search, transcoding) are in the Variables tab; add them in the app settings. Data is in `/DATA/AppData/tunarr/data`. It is ready in about a minute.
