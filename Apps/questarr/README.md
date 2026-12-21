---
site: https://github.com/Doezer/Questarr/wiki
source: https://github.com/Doezer/Questarr
keywords: [games, game downloads, arr, library]
screenshots: [Library, Discover, Release calendar, Downloads]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: IGDB_CLIENT_ID
    group: Game data
    default: ""
    description: >-
      Your IGDB (Twitch) Client ID from dev.twitch.tv/console. Leave it
      out to type it in Questarr instead.
  - name: IGDB_CLIENT_SECRET
    group: Game data
    default: ""
    description: >-
      Your IGDB (Twitch) Client Secret. Leave it out to type it in
      Questarr instead.
  - name: STEAM_API_KEY
    group: Game data
    default: ""
    description: >-
      Steam Web API key, for library import, play time and achievements.
      It can also be saved under Settings, Integrations, Steam.
  - name: NEXUSMODS_API_KEY
    group: Game data
    default: ""
    description: >-
      Nexus Mods API key. It can also be saved under Settings, Services.
  - name: JWT_SECRET
    group: Security
    default: ""
    description: >-
      Signs sign-in sessions. Questarr makes one on first start and keeps
      it in its database, so you only set this to use your own.
  - name: CREDENTIALS_ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      Locks the indexer and download client passwords Questarr saves.
      Made on first start; if you set your own it must be 64 hex
      characters. Don't change it afterwards.
  - name: TRUST_PROXY
    group: Server
    default: ""
    description: >-
      Set to 1 when Questarr is behind a reverse proxy, so it sees real
      visitor addresses.
  - name: QUESTARR_BASE_PATH
    group: Server
    default: ""
    description: >-
      Serve Questarr under a sub-path behind a reverse proxy, like
      /questarr.
  - name: UMASK
    group: Server
    default: "022"
    description: >-
      File permission mask for new files and folders.
  - name: CLASSIFICATION_MODE
    group: Release filtering
    default: "hybrid"
    description: >-
      How releases are sorted into games, patches and DLC: local (only on
      your server), cloud, or hybrid.
  - name: CLASSIFICATION_HOLD_UNKNOWN
    group: Release filtering
    default: "false"
    description: >-
      Set to true to hold releases Questarr can't sort for your review
      instead of downloading them.
  - name: SEARCH_INDEXER_TIMEOUT_MS
    group: Search
    default: "30000"
    description: >-
      How long to wait for each indexer, in milliseconds (1000 to 300000).
  - name: SEARCH_MAX_CONCURRENT_PER_INDEXER
    group: Search
    default: "2"
    description: >-
      How many searches run at once on each indexer (1 to 10).
---

# Questarr

Questarr is the *arr app for video games. Add the games you want, and it watches your indexers, sends releases to your download client and keeps your game library in order.

## Features

- Game details, covers and release dates from IGDB
- Searches Torznab and Newznab indexers, works with Prowlarr
- Sends downloads to qBittorrent, Transmission, SABnzbd and more
- Tells patches, DLC and full games apart before downloading
- Wishlist, calendar, Steam library import and stats

## How to use

1. Open Questarr and create your admin account.
2. Add your IGDB (Twitch) Client ID and Client Secret.
3. Add your indexers and download client under Settings.
4. Search for a game and add it to your wishlist.

## Before you install

Nothing needs setting first. Open http://[ZIMAOS-IP-ADDRESS]:7030 and make your admin account; there is no default password. Questarr needs a free IGDB Client ID and Client Secret from dev.twitch.tv/console, which it asks for on first start. Its sign-in and password-locking keys are made on first start and kept in its database, so back up the app's data folder. Your ZimaOS storage is shared at /DATA for download folders. More settings are in the Variables tab and are added in the app settings.
