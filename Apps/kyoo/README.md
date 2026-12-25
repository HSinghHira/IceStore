---
site: https://github.com/zoriya/Kyoo
source: https://github.com/zoriya/Kyoo
screenshots: [Browse, Home, Series page, Player]
keywords: [movies, tv shows, anime, video streaming, media server, transcoding, Jellyfin, Plex]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: Server
    default: "http://localhost:7832"
    description: >-
      The address people open Kyoo on, like http://[ZIMAOS-IP-ADDRESS]:7832. Only needed for OIDC sign-in.
  - name: DISABLE_REGISTRATION
    group: Access
    default: "false"
    description: >-
      Set to true to stop new sign-ups. Make your own account first.
  - name: GUEST_CLAIMS
    group: Access
    default: "{\"permissions\": [\"core.read\"], \"verified\": true}"
    description: >-
      What people who are not signed in can do. Set it to none so they must sign in first.
  - name: EXTRA_CLAIMS
    group: Access
    default: "{\"permissions\": [\"core.read\", \"core.play\"], \"verified\": false}"
    description: >-
      What new accounts can do. Set verified to true so you don't have to approve each one.
  - name: LIBRARY_IGNORE_PATTERN
    group: Library
    default: ".*/[dD]ownloads?/.*"
    description: >-
      A pattern of paths the scanner skips.
  - name: THEMOVIEDB_API_ACCESS_TOKEN
    group: Metadata
    default: ""
    description: >-
      Your own TheMovieDatabase read access token. Blank uses Kyoo's own.
  - name: TVDB_APIKEY
    group: Metadata
    default: ""
    description: >-
      Your own TheTVDB API key. Blank uses Kyoo's own.
  - name: TVDB_PIN
    group: Metadata
    default: ""
    description: >-
      Your TheTVDB subscriber PIN.
  - name: GOCODER_PRESET
    group: Transcoding
    default: "fast"
    description: >-
      The transcoding speed preset: faster means lower quality.
  - name: GOCODER_DOWNLOAD_CONCURRENCY
    group: Transcoding
    default: "5"
    description: >-
      How many offline downloads can be transcoded at once.
  - name: EXTRA_OIDC_REDIRECT_URLS
    group: OIDC
    default: ""
    description: >-
      Extra places OIDC sign-in may return to
  - name: OIDC_GOOGLE_CLIENTID
    group: OIDC
    default: ""
    description: >-
      Add sign-in with another service, here Google. For each service set OIDC_GOOGLE_NAME, _LOGO, _CLIENTID, _SECRET, _AUTHORIZATION, _TOKEN, _PROFILE, _SCOPE and _AUTHMETHOD (with your own name in place of GOOGLE), as in Kyoo's docs.
---

# Kyoo

Kyoo is a self-hosted media server for movies, series and anime. It scans your video folders, finds each title on TheMovieDatabase and TheTVDB for posters and details, and streams to any browser with on-the-fly transcoding and automatic quality switching. It keeps watch history and progress for each user, has subtitles (including styled anime subtitles), and lets you download videos for offline use. PostgreSQL runs inside this one app.

## Features

- Movies, series and anime with posters and details found for you
- On-the-fly transcoding with automatic quality switching
- Watch history and resume for each user
- Subtitles, including styled ASS subtitles
- Accounts with permissions, and optional OIDC sign-in
- Apps for Android and the web

## How to use

1. Open the app and make an account. The first account is the admin.
2. Kyoo scans your Media folder by itself and adds what it finds.
3. Open a movie or episode and press play.

## Before you install

The first account you make in the app is the admin. Kyoo looks up posters and details on TheMovieDatabase and TheTVDB, so it needs internet access.
