---
source: https://github.com/ecoblaster/MediaLens
screenshots: [Dashboard, Direct play check, Charts, Media browser]
keywords: [media info, HDR, Dolby Vision, codecs, library, MediaInfo, Atmos, analyzer]
variables:
  - name: MEDIALENS_AUTO_SCAN_ENABLED
    group: Scanning
    default: "true"
    description: >-
      Find new and changed files by itself.
  - name: MEDIALENS_FILE_STABILITY_SECONDS
    group: Scanning
    default: "60"
    description: >-
      Seconds a new file must stay the same before it is read.
  - name: MEDIALENS_RECONCILE_MINUTES
    group: Scanning
    default: "15"
    description: >-
      How often to check the library for missed changes.
---

# MediaLens

MediaLens scans your movie and TV library without changing it and tells you what is in each file. See HDR and Dolby Vision profiles, audio formats like Atmos, codecs, resolutions and subtitles, filter the whole library by them, and check which files will play directly on your TV or streaming box.

## Features

- HDR and Dolby Vision details
- Audio, codec and subtitle info
- Filter the library by any of them
- Device playback checks
- Watches for new files
- Read-only, never changes your media

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8757.
2. Follow the setup wizard and add /media/movies and /media/tv.
3. Wait for the first scan and browse the results.

## Before you install

More settings are in the Variables tab; add them in the app settings.
