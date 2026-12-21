---
site: https://romm.app/
source: https://github.com/rommapp/romm
keywords: [retro games, roms, emulation, game library, gaming]
screenshots: [Library, Home]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SCREENSCRAPER_USER
    group: Metadata
    default: ""
    description: >-
      Your ScreenScraper user name.
  - name: SCREENSCRAPER_PASSWORD
    group: Metadata
    default: ""
    description: >-
      Your ScreenScraper password.
  - name: RETROACHIEVEMENTS_API_KEY
    group: Metadata
    default: ""
    description: >-
      A RetroAchievements API key.
  - name: STEAMGRIDDB_API_KEY
    group: Metadata
    default: ""
    description: >-
      A SteamGridDB API key, for cover art.
  - name: IGDB_CLIENT_ID
    group: Metadata
    default: ""
    description: >-
      A Twitch client ID for IGDB.
  - name: IGDB_CLIENT_SECRET
    group: Metadata
    default: ""
    description: >-
      The Twitch client secret for IGDB.
  - name: MOBYGAMES_API_KEY
    group: Metadata
    default: ""
    description: >-
      A MobyGames API key.
  - name: HASHEOUS_API_ENABLED
    group: Metadata
    default: "true"
    description: >-
      Match games by file hash with Hasheous.
  - name: LAUNCHBOX_API_ENABLED
    group: Metadata
    default: "false"
    description: >-
      Set true to use LaunchBox metadata.
  - name: SCAN_WORKERS
    group: Performance
    default: "4"
    description: >-
      How many ROMs are scanned at once.
  - name: WEB_SERVER_CONCURRENCY
    group: Performance
    default: "4"
    description: >-
      Web workers; raise for several users at once.
  - name: ENABLE_RESCAN_ON_FILESYSTEM_CHANGE
    group: Scanning
    default: "false"
    description: >-
      Set true to rescan when files change.
  - name: ENABLE_SCHEDULED_RESCAN
    group: Scanning
    default: "false"
    description: >-
      Set true for a nightly rescan.
  - name: OIDC_ENABLED
    group: Sign-in
    default: "false"
    description: >-
      Set true to sign in with an OpenID Connect server.
  - name: OIDC_PROVIDER
    group: Sign-in
    default: ""
    description: >-
      Your OIDC provider name, like authentik.
  - name: OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The OIDC client ID.
  - name: OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The OIDC client secret.
  - name: OIDC_SERVER_APPLICATION_URL
    group: Sign-in
    default: ""
    description: >-
      Your OIDC server's application address.
  - name: OIDC_REDIRECT_URI
    group: Sign-in
    default: ""
    description: >-
      The address you open RomM at, followed by /api/oauth/openid.
---

# RomM

RomM (ROM Manager) organizes your game ROMs with cover art, descriptions and ratings fetched from IGDB, ScreenScraper and others, and lets you play many systems right in the browser. Share your library with family, keep saves and states, and track achievements. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Scans your ROM folders and fetches covers and metadata
- Play in the browser with EmulatorJS and RuffleRS
- Saves, states and screenshots kept per user
- Collections, favourites and RetroAchievements
- Several users with roles, and a Tinfoil feed for Switch

## How to use

1. Put your ROMs in /DATA/Media/Games, one folder per system (like snes, gba, psx).
2. Open RomM right away and make the admin account.
3. Run a scan from the Library menu.

## Before you install

The first visit makes the admin account, so do it right after installing.

RomM expects one folder per system in /DATA/Media/Games (like snes, n64, psx, gba); see the RomM docs for the folder names.

Covers and details need metadata keys. Hasheous works without one; add ScreenScraper, SteamGridDB or IGDB keys in the app settings for more.
