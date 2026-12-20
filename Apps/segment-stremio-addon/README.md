---
source: https://github.com/worph/segment-stremio-addon
keywords: [stremio, add-on, transcoding, streaming, videos]
services:
  - { name: Setup page, path: /, icon: globe }
variables:
  - name: SCHEME
    group: Address
    default: "http"
    description: >-
      https when you reach the add-on through an https reverse
      proxy (needed for Stremio on the web and phones).
  - name: SEGMENT_DURATION
    group: Transcoding
    default: "4"
    description: >-
      Length of each video piece in seconds.
  - name: PREFETCH_SEGMENTS
    group: Transcoding
    default: "4"
    description: >-
      How many pieces to transcode ahead of the one playing.
  - name: HASH_API_SEED
    group: Security
    default: ""
    description: >-
      The seed for the add-on's URL key. Empty makes one for
      you. Changing it changes the add-on URL, so reinstall it
      in Stremio.
---

# Segment Stremio Addon

Segment Stremio Addon puts the videos on your server into Stremio. It scans a folder, shows your films and shows as a catalog, and streams them as HLS, transcoding with FFmpeg on the fly in several qualities, or plays the original file directly when Stremio can. Each audio language gets its own stream and subtitles come along too. This app turns on the add-on's API key for each install.

## Features

- Your media folder as a Stremio catalog
- On-the-fly HLS transcoding in several qualities
- Direct Play of the original file with seeking
- Separate streams per audio language
- Embedded subtitles as WebVTT
- Cached segments for instant seeking and replay

## How to use

1. Open the app: the setup page shows the add-on's manifest URL.
2. Click Install in Stremio, or paste the URL in Stremio under Settings, Addons.
3. Find your videos under SSA in Stremio's catalogs.

## Before you install

Pick your video folder before you install. Transcoding uses a lot of CPU while you watch; Direct Play does not.

The add-on address on the setup page contains a key. Anyone with that address can watch your library, so keep it private.
