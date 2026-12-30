---
site: https://github.com/ScotyLucas/kinora
source: https://github.com/ScotyLucas/kinora
screenshots: [Home, Film page]
keywords: [media server, movies, TV shows, Jellyfin, Plex, Emby, transcoding, watch party]
variables:
  - name: KINORA_PUBLIC_URL
    group: Network
    default: ""
    description: >-
      Public address for invite links and QR codes.
  - name: KINORA_TMDB_KEY
    group: Metadata
    default: ""
    description: >-
      TMDb API key.
  - name: KINORA_ENCODER
    group: Transcoding
    default: "auto"
    description: >-
      auto or h264_qsv or h264_vaapi or h264_nvenc or libx264.
  - name: KINORA_SCAN_INTERVAL_MIN
    group: Library
    default: "15"
    description: >-
      Minutes between library scans. 0 turns it off.
  - name: KINORA_SERVER_NAME
    group: Server
    default: "Kinora"
    description: >-
      Server name.
  - name: KINORA_JELLYFIN_COMPAT
    group: Jellyfin API
    default: ""
    description: >-
      Set to 1 to open the Jellyfin-compatible API on port 8097
      inside the container.
---

# Kinora

Kinora is a self-hosted media server for movies and TV shows, an alternative to Jellyfin and Plex. It is one small program with a web player in English, German and Hungarian, profiles, smart collections, watch parties and hardware transcoding. There are apps for iPhone, iPad, Mac and Apple TV, and an optional Jellyfin-compatible API for other players.

## Features

- Movies and series with TMDb posters and details
- Web player with transcoding on Intel, AMD and NVIDIA
- Profiles, smart collections, favourites and ratings
- Watch parties and quick connect codes for TVs
- Downloads for offline viewing
- Apps for Apple devices and a Jellyfin-compatible API

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8634 in your browser.
2. Follow the setup wizard to name the server and make the admin account.
3. Add your media folders from /media.
4. Add a TMDb key in Admin for posters and details.

## Before you install

Your /DATA/Media folder appears as /media inside Kinora, read only. The setup works only from your home network. Finish it right after you install. More settings are in the Variables tab; add them in the app settings.
