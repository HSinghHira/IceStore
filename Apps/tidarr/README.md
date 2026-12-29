---
site: https://github.com/cstaelen/tidarr
source: https://github.com/cstaelen/tidarr
screenshots: [Search results, Home]
keywords: [tidarr, tidal, music downloader, flac, hi-res, lidarr]
variables:
  - name: ADMIN_PASSWORD
    group: Login
    default: ""
    description: >-
      A password for the web page.
  - name: PLEX_URL
    group: Library
    default: ""
    description: >-
      Your Plex address, to refresh the library after downloads.
  - name: PLEX_TOKEN
    group: Library
    default: ""
    description: >-
      Your Plex token.
  - name: JELLYFIN_URL
    group: Library
    default: ""
    description: >-
      Your Jellyfin address.
  - name: JELLYFIN_API_KEY
    group: Library
    default: ""
    description: >-
      A Jellyfin API key.
---

# Tidarr

Tidarr downloads music from Tidal in high quality with a web page. Search for albums, tracks, artists and playlists, pick the quality and download them with tags and covers, ready for Plex, Jellyfin, Navidrome or Lidarr. It needs a paid Tidal account.

## Features

- Search and download from Tidal
- Up to lossless and hi-res quality
- Albums, artists, playlists and mixes
- Tags and cover art
- Plex, Jellyfin and Lidarr hooks

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8203.
2. Sign in to Tidal with the link it shows.
3. Search and download. Music lands in /DATA/Media/Music/Tidarr.

## Before you install

Start the installation. It is ready in a few seconds. You need a paid Tidal account. Set ADMIN_PASSWORD in the app settings to ask for a login.
