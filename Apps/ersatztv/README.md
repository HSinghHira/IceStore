---
screenshots: [Channel guide]
site: https://ersatztv.org/
keywords: [live tv, iptv, tv channels, epg, plex, jellyfin, Pseudotv]
services:
  - { name: ErsatzTV, path: /, icon: monitor }
  - { name: Channel list (M3U), path: /iptv/channels.m3u, icon: file-code }
  - { name: TV guide (XMLTV), path: /iptv/xmltv.xml, icon: table }
variables:
  - name: OIDC__Authority
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The address of your OpenID Connect provider, like
      https://auth.example.com/application/o/ersatztv/. With this, the
      client id and the secret set, the web app asks for a login.
  - name: OIDC__ClientId
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client id ErsatzTV has in your OpenID Connect provider.
  - name: OIDC__ClientSecret
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      The client secret ErsatzTV has in your OpenID Connect provider.
  - name: OIDC__LogoutUri
    group: Sign in with OpenID Connect
    default: ""
    description: >-
      Where to send the browser to sign out at your provider. Leave it out if
      your provider doesn't need one.
  - name: ETV_BASE_URL
    group: Server
    default: ""
    description: >-
      A sub-path when ErsatzTV is behind a reverse proxy at one, like /etv.
      Start it with a slash. Leave it out to serve from the root.
  - name: ETV_MAXIMUM_UPLOAD_MB
    group: Server
    default: "10"
    description: >-
      The largest file, in MB, that can be uploaded in the web app, like a
      channel logo or watermark.
  - name: ETV_ALLOW_SHARED_PLEX_SERVERS
    group: Media sources
    default: ""
    description: >-
      Set to true to also list Plex servers that are shared with your Plex
      account, not only ones you own.
  - name: ETV_JF_PAGE_SIZE
    group: Media sources
    default: "10"
    description: >-
      How many items ErsatzTV asks Jellyfin for at a time while scanning.
  - name: ETV_SLOW_DB_MS
    group: Logs
    default: ""
    description: >-
      Logs database queries slower than this many milliseconds. Leave it out
      to log none.
  - name: ETV_SLOW_API_MS
    group: Logs
    default: ""
    description: >-
      Logs media server requests slower than this many milliseconds. Leave it
      out to log none.
---

# ErsatzTV

ErsatzTV turns your media library into live TV channels, complete with a TV guide. Build channels from local folders, Plex, Jellyfin or Emby, schedule what plays, and stream them to any IPTV app or as a tuner in your media server. The new [ErsatzTV next](https://github.com/ErsatzTV/next) engine is built in and is the default for streaming.

## Features

- Channels from local folders, Plex, Jellyfin, Emby
- Schedules with blocks, playlists, filler and scripted schedules
- M3U channel list and XMLTV guide for any IPTV app
- Works as an HDHomeRun tuner in Plex, Jellyfin and Emby
- Music videos, subtitles, watermarks and channel logos
- Video conversion on the fly, with the ErsatzTV next engine

## How to use

1. Open ErsatzTV from your dashboard.
2. Under Media Sources, add a local library pointing at a folder under /DATA, or connect Plex, Jellyfin or Emby.
3. Make a channel and a schedule, then build its playout.
4. In an IPTV app, use `http://[ZIMAOS-IP-ADDRESS]:7147/iptv/channels.m3u` for channels and `http://[ZIMAOS-IP-ADDRESS]:7147/iptv/xmltv.xml` for the guide.

## Before you install

Nothing needs to be set first. ErsatzTV has no login unless you add OpenID Connect sign-in (Variables tab), so keep it on your home network. Your ZimaOS storage is shared at `/DATA`, so local libraries can point at folders like `/DATA/Media/Shows`. Plex, Jellyfin and Emby can add it as an HDHomeRun tuner at `http://[ZIMAOS-IP-ADDRESS]:7147`. Hardware transcoding is not set up, so video that needs converting uses the CPU. More settings are in the Variables tab; add them in the app settings. Data is in `/DATA/AppData/ersatztv/config`. It is ready in about a minute.
