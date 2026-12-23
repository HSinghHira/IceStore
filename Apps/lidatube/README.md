---
site: https://github.com/TheWicklowWolf/LidaTube
source: https://github.com/TheWicklowWolf/LidaTube
screenshots: [Dark mode, Light mode]
keywords: [Lidarr, music, yt-dlp, YouTube, downloader, albums, arr]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: lidarr_api_timeout
    group: Lidarr
    default: "120"
    description: >-
      Timeout for Lidarr API calls, in seconds.
  - name: library_scan_on_completion
    group: Lidarr
    default: "True"
    description: >-
      Ask Lidarr to scan its library when done.
  - name: attempt_lidarr_import
    group: Lidarr
    default: "False"
    description: >-
      Try to import each song straight into Lidarr.
  - name: thread_limit
    group: Downloads
    default: "1"
    description: >-
      How many downloads run at once.
  - name: sleep_interval
    group: Downloads
    default: "0"
    description: >-
      Seconds to wait between downloads.
  - name: fallback_to_top_result
    group: Downloads
    default: "False"
    description: >-
      Use the top result when nothing matches.
  - name: minimum_match_ratio
    group: Downloads
    default: "90"
    description: >-
      Lowest match percentage that counts.
  - name: secondary_search
    group: Downloads
    default: "YTS"
    description: >-
      Second search method: YTS or YTDLP.
  - name: preferred_codec
    group: Downloads
    default: "mp3"
    description: >-
      The audio format to save.
  - name: sync_schedule
    group: General
    default: ""
    description: >-
      Hours to run by itself, comma separated, like 2, 20.
---

# LidaTube

LidaTube reads the list of wanted albums from your Lidarr, searches YouTube for each track and downloads the matches with yt-dlp as MP3s, sorted into album folders. It can ask Lidarr to scan or import them when done, and run by itself on a schedule.

## Features

- Reads the wanted albums from Lidarr
- Finds each track on YouTube and downloads it with yt-dlp
- Match ratio and fallback to the top result
- Scan or import into Lidarr when done
- Scheduled runs
- Light and dark web page

## How to use

1. Open LidaTube and click the gear to fill in your Lidarr address and API key.
2. Click Get Lidarr Wanted, pick the albums and click Start.
3. Point Lidarr at the downloads folder, or turn on the Lidarr import.

## Before you install

LidaTube works with **Lidarr** (also in IceStore). Fill in your Lidarr address and API key on its settings page (the gear) or with `lidarr_address` and `lidarr_api_key`. Downloads go to `/DATA/Downloads/lidatube`; add that folder to Lidarr or turn on `attempt_lidarr_import`. Put a `cookies.txt` in the config folder if YouTube asks yt-dlp to sign in.
