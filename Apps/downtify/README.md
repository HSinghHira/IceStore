---
site: https://downtify.henriquesebastiao.com/
source: https://github.com/henriquesebastiao/downtify
keywords: [spotify, music downloader, music, mp3, playlists]
screenshots: [Home, Library, Playlist, Now playing]
variables:
  - name: DOWNTIFY_DISABLE_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true to turn accounts off. Anyone who reaches the server is the
      admin, so only do this if only you can reach it.
  - name: DOWNTIFY_DISABLE_LOCAL_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      Set to true to allow only single sign-on. Needs the three OIDC settings below.
  - name: DOWNTIFY_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      The address of your sign-in provider (Authentik, Keycloak, ...).
  - name: DOWNTIFY_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your sign-in provider.
  - name: DOWNTIFY_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your sign-in provider.
  - name: DOWNTIFY_OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      The return address to register with the provider, like
      http://192.168.1.20:7316/api/auth/oidc/callback. Worked out for you when empty.
  - name: DOWNTIFY_OIDC_ADMIN_GROUPS
    group: Sign-in
    default: ""
    description: >-
      Groups from your provider that become Downtify admins, separated by commas.
  - name: DOWNTIFY_TRUSTED_PROXIES
    group: Sign-in
    default: ""
    description: >-
      The address of your reverse proxy, if you use one, like 172.18.0.0/16.
  - name: DOWNTIFY_MONITOR_SYNC_TIME
    group: Downloads
    default: ""
    description: >-
      Time of day, like 03:00, when Playlist Monitor checks your daily playlists.
  - name: DOWNTIFY_TRASH
    group: Downloads
    default: "false"
    description: >-
      Set to true so removed songs go to a trash for 30 days first.
  - name: DOWNTIFY_COOKIES_FILE
    group: Downloads
    default: ""
    description: >-
      A YouTube cookies.txt inside the container, for age-restricted songs. You can
      also upload it in the web page.
  - name: DOWNTIFY_FORCE_IPV4
    group: Downloads
    default: ""
    description: >-
      Set to 1 if YouTube downloads fail over IPv6.
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      A PostgreSQL address, like postgresql://user:password@host:5432/downtify.
      Leave it out to use SQLite in the data folder.
  - name: DOWNTIFY_DISCOVERY
    group: Server
    default: "true"
    description: >-
      Set to false to stop announcing the server to the phone apps.
  - name: DOWNTIFY_LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warning or error.
---

# Downtify

Downtify is a music downloader with a player built in. Paste a Spotify, YouTube Music, Deezer or SoundCloud link and it saves the songs to your music folder with cover art, lyrics and tags. It needs no Spotify account or API key.

## Features

- Paste a song, album, artist or playlist link, or just search
- Cover art, synced lyrics and full tags; MP3, FLAC, M4A, OGG or Opus
- A player in the browser with lyrics, a queue, playlists and podcasts
- Playlist Monitor keeps playlists up to date every day
- Accounts for everyone at home, with optional single sign-on
- Playlists that Navidrome, Jellyfin and Plex pick up
- Android and iOS apps

## How to use

1. Open the app and sign in with `admin` / `downtify`.
2. Change that password in Settings, then General.
3. Paste a link in the box and press download. Songs land in `/DATA/Media/Music`.

## Before you install

Downtify starts with a well-known login, `admin` / `downtify`. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7316` right after installing and change the password in Settings, then General. Songs are saved in `/DATA/Media/Music`, so Navidrome, Jellyfin or Plex can pick them up; settings and the library database are in `/DATA/AppData/downtify/data`. Single sign-on, Playlist Monitor, YouTube cookies and the other settings are in the Variables tab and are added in the app settings. Only download music you have the right to keep.
