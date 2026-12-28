---
site: https://github.com/kennethsible/mkvpriority
source: https://github.com/kennethsible/mkvpriority
keywords: [mkv, subtitles, audio tracks, radarr, sonarr, media, anime, mkvpropedit]
variables:
  - name: MKVPRIORITY_WEBHOOK_HOST
    group: Webhook
    default: "0.0.0.0"
    description: >-
      Address the webhook listens on.
---

# MKVPriority

MKVPriority sets the default and forced flags on audio and subtitle tracks in MKV files, using scores you set for language, codec, channels and track names. Your player then picks the right dub, the original audio or the signs-and-songs subtitles by itself. It edits the flags in place without remuxing, scans your library on a schedule and can be called by Radarr and Sonarr when they import a file.

## Features

- Scores tracks by language, codec, channels and name
- Sets default and forced flags without remuxing
- Scans the library on a cron schedule
- Webhook for Radarr and Sonarr imports
- Archive so each file is done only once
- Separate configs per Radarr/Sonarr tag

## How to use

1. Put your MKV files under /DATA/Media, or change the media folder in the app settings.
2. Edit /DATA/AppData/mkvpriority/config/config.toml in the Files app to choose your languages.
3. The library is scanned every day. Restart the app after config changes.
4. For Radarr or Sonarr, add mkvpriority.sh from the config folder as a custom script and set its host to [ZIMAOS-IP-ADDRESS] and port 8406.

## Before you install

MKVPriority has no web page. It works in the background; watch the app log to see which files it changed. It changes your MKV files in place. Try it on a copy of a few files first.
