---
source: https://github.com/FoxxMD/multi-scrobbler
keywords: [scrobbling, last.fm, listenbrainz, music, jellyfin, plex, spotify]
screenshots: [Dashboard, Source details, Plays, Logs]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BASE_URL
    group: General
    default: ""
    description: >-
      The address you open Multi-Scrobbler at, like
      http://[ZIMAOS-IP-ADDRESS]:7137. Used for Spotify and
      Last.fm sign-in callbacks.
  - name: JELLYFIN_URL
    group: Jellyfin
    default: ""
    description: >-
      Your Jellyfin address, like http://[ZIMAOS-IP-ADDRESS]:8096.
  - name: JELLYFIN_USER
    group: Jellyfin
    default: ""
    description: >-
      The Jellyfin user whose plays are scrobbled.
  - name: JELLYFIN_APIKEY
    group: Jellyfin
    default: ""
    description: >-
      A Jellyfin API key (Dashboard, API Keys).
  - name: PLEX_URL
    group: Plex
    default: ""
    description: >-
      Your Plex address, like http://[ZIMAOS-IP-ADDRESS]:32400.
  - name: PLEX_TOKEN
    group: Plex
    default: ""
    description: >-
      Your Plex token.
  - name: PLEX_USERS_ALLOW
    group: Plex
    default: ""
    description: >-
      Only scrobble these Plex users (comma separated).
  - name: SUBSONIC_URL
    group: Subsonic and Navidrome
    default: ""
    description: >-
      Your Navidrome or Subsonic server address.
  - name: SUBSONIC_USER
    group: Subsonic and Navidrome
    default: ""
    description: >-
      The user to log in with.
  - name: SUBSONIC_PASSWORD
    group: Subsonic and Navidrome
    default: ""
    description: >-
      That user's password.
  - name: SPOTIFY_CLIENT_ID
    group: Spotify
    default: ""
    description: >-
      Client ID of your Spotify developer app.
  - name: SPOTIFY_CLIENT_SECRET
    group: Spotify
    default: ""
    description: >-
      Client secret of your Spotify developer app.
  - name: SPOTIFY_REDIRECT_URI
    group: Spotify
    default: ""
    description: >-
      The callback address, only when it differs from
      BASE_URL/callback.
  - name: LZ_USER
    group: ListenBrainz
    default: ""
    description: >-
      Your ListenBrainz user name.
  - name: LZ_TOKEN
    group: ListenBrainz
    default: ""
    description: >-
      Your ListenBrainz user token.
  - name: LASTFM_API_KEY
    group: Last.fm
    default: ""
    description: >-
      API key from your Last.fm API account.
  - name: LASTFM_SECRET
    group: Last.fm
    default: ""
    description: >-
      Shared secret from your Last.fm API account.
  - name: MALOJA_URL
    group: Maloja
    default: ""
    description: >-
      Your Maloja server address.
  - name: MALOJA_API_KEY
    group: Maloja
    default: ""
    description: >-
      A Maloja API key.
  - name: DISABLE_WEB
    group: General
    default: ""
    description: >-
      true turns the dashboard off.
---

# Multi-Scrobbler

Multi-Scrobbler watches what you play everywhere (Jellyfin, Plex, Spotify, Navidrome and other Subsonic servers, Kodi, Chromecast, YouTube Music and more) and scrobbles it to Last.fm, ListenBrainz, Maloja, Koito and others. A dashboard shows each source and client and what was sent.

## Features

- Over 30 sources, including Jellyfin, Plex, Spotify, Subsonic, Kodi and Chromecast
- Clients for Last.fm, Libre.fm, ListenBrainz, Maloja, Koito and Discord now playing
- Several sources and clients at once, for several people
- Catches up on missed plays and avoids duplicate scrobbles
- Dashboard with status and recent scrobbles per source and client
- Set up with variables or JSON files in the config folder

## How to use

1. Add the variables for your source (like JELLYFIN_URL and JELLYFIN_APIKEY) and client (like LZ_TOKEN and LZ_USER) in the app settings.
2. Restart the app.
3. Open the dashboard and check each source and client is green.

## Before you install

- **Add your sources and clients** as variables in the app settings (listed in the Variables tab), or as JSON files in the `config` folder (see upstream's docs for more sources).
- **Spotify and Last.fm** send you back to Multi-Scrobbler after you allow access. Set `BASE_URL` to http://[ZIMAOS-IP-ADDRESS]:7137 and use the callback address the dashboard shows when you make the Spotify or Last.fm app.
- **There is no login.** Keep the dashboard on your home network.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Multi-Scrobbler is at http://[ZIMAOS-IP-ADDRESS]:7137.
