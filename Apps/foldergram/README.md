---
site: https://foldergram.app
source: https://github.com/foldergram/foldergram
screenshots: [Home feed, Library]
keywords: [photo gallery, photos, videos, feed, reels, albums, Instagram, Google Photos]
variables:
  - name: GALLERY_EXCLUDED_FOLDERS
    group: Library
    default: ""
    description: >-
      Folders to skip, comma separated, by name or path, like
      @eaDir,thumbnails,Archive/cache.
  - name: VIDEO_DELIVERY_MODE
    group: Videos
    default: "streaming"
    description: >-
      streaming plays new videos as they are needed; previews
      saves an MP4 copy of each one.
  - name: HLS_CACHE_MAX_BYTES
    group: Videos
    default: "2147483648"
    description: >-
      Most space in bytes the video stream cache may use.
  - name: HLS_CACHE_MAX_AGE_HOURS
    group: Videos
    default: "24"
    description: >-
      Hours video stream pieces are kept.
  - name: HLS_TRANSCODE_CONCURRENCY
    group: Videos
    default: "1"
    description: >-
      How many videos are converted at once.
  - name: SCAN_DERIVATIVE_CONCURRENCY
    group: Library
    default: "4"
    description: >-
      How many photos are processed at once during a scan.
  - name: IMMICH_URL
    group: Immich
    default: ""
    description: >-
      Your Immich address
  - name: IMMICH_API_KEY
    group: Immich
    default: ""
    description: >-
      An Immich API key for that address.
  - name: CSRF_TRUSTED_ORIGINS
    group: Server
    default: ""
    description: >-
      Extra browser addresses allowed to make changes
  - name: LOG_VERBOSE
    group: Logs
    default: "0"
    description: >-
      Set to 1 for more detailed logs.
---

# Foldergram

Foldergram turns your photo folders into a private, Instagram-style feed. Each folder becomes a profile and each photo or video a post. Scroll a home feed, watch videos as reels, like and collect posts, and see photos on a map. Your files stay where they are.

## Features

- Home feed with recent, rediscover and random views
- Each folder is a profile, each file is a post
- Videos play as reels, streamed in the browser
- Likes, collections, search and places on a map
- Optional admin password and a link to Immich albums

## How to use

1. Put photos in folders inside /DATA/Gallery, one folder for each album.
2. Open http://[ZIMAOS-IP-ADDRESS]:8561 in your browser.
3. Click More, then Settings, and start a scan.
4. Scroll the home feed, or open Library to see every folder.

## Before you install

Foldergram shows the folders in /DATA/Gallery. Each folder that has photos or videos in it becomes one profile. Set INITIAL_ADMIN_PASSWORD before the first start if you want a password. Without one, anyone on your network can open it, and you can still add a password later in Settings. The first scan of a big library takes a while, because Foldergram makes small copies of every photo. More settings are in the Variables tab; add them in the app settings.
