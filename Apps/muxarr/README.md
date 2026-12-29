---
site: https://muxarr.app
source: https://github.com/KirovAir/muxarr
screenshots: [Dashboard, File details with track preview, Profiles, Statistics]
keywords: [audio tracks, subtitles, mkv, remux, Sonarr, Radarr, arr, media cleanup]
variables:
  - name: UMASK
    group: Files
    default: "022"
    description: >-
      Permission mask for files Muxarr writes, for example 002 for
      group-writable libraries.
  - name: MUXARR__AUTH__RESET
    group: Login
    default: ""
    description: >-
      Set to true to remove the login on the next start if you
      lost the password. Remove it again afterwards.
---

# Muxarr

Muxarr scans your films and shows and strips the audio and subtitle tracks in languages you never use, so files get smaller and players pick the right track. It never re-encodes, works with MKV and MP4, and asks Sonarr and Radarr for each title's original language so that track is always kept.

## Features

- Removes unwanted audio and subtitle tracks from MKV and MP4 without re-encoding
- Profiles per folder with language rules, track order and default tracks
- Original language from Sonarr and Radarr, with webhooks for new imports
- Preview of every change before a file is touched
- Dashboard and statistics on languages, codecs and space saved
- Optional login and a small API for dashboards

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8588 in your browser.
2. Follow the setup wizard and set a username and password.
3. Connect Sonarr and Radarr if you use them.
4. Create a profile with your media folders under /DATA and your language rules, then scan.

## Before you install

Your whole /DATA folder is shared with Muxarr so it can reach your media. Muxarr changes your files. Preview first and keep a backup of anything you cannot replace. More settings are in the Variables tab; add them in the app settings.
