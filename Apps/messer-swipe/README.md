---
source: https://github.com/jakobbjelver/messer-swipe
screenshots: [Swipe deck, Light theme]
keywords: [movie night, what to watch, swipe, Jellyfin, Plex, Emby, TMDB, Tinder for movies]
variables:
  - name: PROVIDER_LOCK
    group: Provider
    default: "true"
    description: >-
      Keep everyone on the provider you set.
  - name: JELLYFIN_PUBLIC_URL
    group: Jellyfin
    default: ""
    description: >-
      The Jellyfin address phones use, if it differs from
      JELLYFIN_URL.
  - name: JELLYFIN_USE_WATCHLIST
    group: Jellyfin
    default: "false"
    description: >-
      Add matches to the Jellyfin watchlist.
  - name: JELLYFIN_ADMIN_USERNAME
    group: Jellyfin
    default: ""
    description: >-
      The Jellyfin user who becomes the Messer Swipe admin.
  - name: EMBY_URL
    group: Emby
    default: ""
    description: >-
      The address of your Emby server.
  - name: EMBY_PUBLIC_URL
    group: Emby
    default: ""
    description: >-
      The Emby address phones use, if it differs.
  - name: PLEX_URL
    group: Plex
    default: ""
    description: >-
      The address of your Plex server.
  - name: PLEX_TOKEN
    group: Plex
    default: ""
    description: >-
      Your Plex token.
  - name: PLEX_PUBLIC_URL
    group: Plex
    default: ""
    description: >-
      The Plex address phones use, if it differs.
  - name: TMDB_ACCESS_TOKEN
    group: TMDB
    default: ""
    description: >-
      A TMDB read access token, for the tmdb provider or extra
      details.
  - name: TMDB_DEFAULT_REGION
    group: TMDB
    default: ""
    description: >-
      Your country code for streaming services, like US.
  - name: ADMIN_USERNAME
    group: Sign-in
    default: ""
    description: >-
      The user name of the global admin.
  - name: HIDE_PASSWORD_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      Hide the password form on a Jellyfin install that has Quick
      Connect.
---

# Messer Swipe

Messer Swipe turns "what should we watch?" into a deck everyone can agree on. One person starts a session, the others join from their phones, and everyone swipes left or right on titles from your Jellyfin, Plex or Emby server, or from TMDB with no server at all. The app shows the titles two people liked, or that everyone did.

## Features

- Swipe sessions for one person or a whole group
- Works with Jellyfin, Emby, Plex or TMDB
- Matches when two people, or everyone, like the same title
- Mobile-first and installable on a phone
- Small SQLite database, makes its own secret key

## How to use

1. Set PROVIDER and the address of your media server, like JELLYFIN_URL, before you install.
2. Open http://[ZIMAOS-IP-ADDRESS]:8675 on your phone.
3. Sign in with your media server account. The first account that signs in is the admin.
4. Start a session and share the code with the others.

## Before you install

Before you install, fill in JELLYFIN_URL with your Jellyfin address. For Plex or Emby, change PROVIDER and add PLEX_URL and PLEX_TOKEN or EMBY_URL in the app settings. The first account that signs in becomes the admin. More settings are in the Variables tab; add them in the app settings.
