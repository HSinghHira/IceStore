---
source: https://github.com/jjdenhertog/spotify-to-plex
screenshots: [Playlists and matches, Matching rules]
keywords: [Spotify, Plex, playlists, music sync, Lidarr, slskd, Tidal, Soundiiz]
variables:
  - name: TIDAL_API_CLIENT_ID
    group: Tidal
    default: ""
    description: >-
      Client ID from the Tidal developer portal, to match missing
      songs on Tidal.
  - name: TIDAL_API_CLIENT_SECRET
    group: Tidal
    default: ""
    description: >-
      Client secret from the Tidal developer portal.
  - name: LIDARR_API_KEY
    group: Downloads
    default: ""
    description: >-
      Your Lidarr API key, to send missing albums to Lidarr.
  - name: SLSKD_API_KEY
    group: Downloads
    default: ""
    description: >-
      Your slskd API key, to download missing songs with Soulseek.
  - name: ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      64 hex characters that encrypt saved Spotify sign-ins. Made
      on first start when empty.
---

# Spotify to Plex

Spotify to Plex copies your Spotify playlists and albums into Plex. It matches every track against your Plex music library with several search methods, makes the playlists in Plex, keeps them in sync on a schedule and lists the songs you don't have yet, so Lidarr, slskd or Tidal can fetch them.

## Features

- Sync any Spotify playlist or album to Plex
- Smart track matching with a track analyzer
- Scheduled automatic syncs
- More than one Spotify user
- Send missing songs to Lidarr or slskd, or match them on Tidal
- MQTT for Home Assistant

## How to use

1. Make a Spotify app at developer.spotify.com and add the Redirect URI from the app settings to it.
2. Put its Client ID and Client Secret in the app settings and restart the app.
3. Open http://[ZIMAOS-IP-ADDRESS]:8697, connect Plex and your Spotify account, then pick a playlist to sync.

## Before you install

Before you install: you need a Spotify app of your own. Spotify only allows this for accounts with Premium. Put SPOTIFY_API_CLIENT_ID and SPOTIFY_API_CLIENT_SECRET in the app settings. Spotify to Plex can't read Spotify without them. The encryption key for saved Spotify sign-ins is made on the first start and kept in the config folder. More settings are in the Variables tab; add them in the app settings.
