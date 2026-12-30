---
source: https://github.com/Dodelidoo-Labs/sonobarr
screenshots: [Similar artists, Preview a song, Settings]
keywords: [Lidarr, music discovery, similar artists, Last.fm, arr, music, recommendations]
variables:
  - name: ROOT_FOLDER_PATH
    group: Lidarr
    default: "/data/media/music/"
    description: >-
      The Lidarr root folder for new artists.
  - name: QUALITY_PROFILE_ID
    group: Lidarr
    default: "1"
    description: >-
      The Lidarr quality profile number.
  - name: METADATA_PROFILE_ID
    group: Lidarr
    default: "1"
    description: >-
      The Lidarr metadata profile number.
  - name: SEARCH_FOR_MISSING_ALBUMS
    group: Lidarr
    default: "false"
    description: >-
      Ask Lidarr to search for albums when an artist is added.
  - name: YOUTUBE_API_KEY
    group: Previews
    default: ""
    description: >-
      A YouTube API key for previews.
  - name: OPENAI_API_KEY
    group: AI
    default: ""
    description: >-
      Key for an OpenAI-compatible service.
  - name: OPENAI_MODEL
    group: AI
    default: "gpt-4o-mini"
    description: >-
      The model name.
  - name: OPENAI_API_BASE
    group: AI
    default: ""
    description: >-
      Base address like http://IP:PORT/v1 for a local service.
  - name: OIDC_CLIENT_ID
    group: Single sign-on
    default: ""
    description: >-
      Client ID from your OIDC provider.
  - name: OIDC_CLIENT_SECRET
    group: Single sign-on
    default: ""
    description: >-
      Client secret from your OIDC provider.
  - name: OIDC_SERVER_METADATA_URL
    group: Single sign-on
    default: ""
    description: >-
      The discovery address of your provider.
  - name: SONOBARR_SUPERADMIN_RESET
    group: Sign-in
    default: "false"
    description: >-
      Set true and restart to apply the admin password again.
---

# Sonobarr

Sonobarr helps you grow your music library. Pick artists from your Lidarr library and it finds similar artists with Last.fm, shows their pictures, top songs and a short bio, and plays YouTube previews. Add the ones you like to Lidarr with one click, or ask an AI for picks. It has user accounts and single sign-on.

## Features

- Similar artists from Last.fm, seeded by your Lidarr library
- One-click add to Lidarr
- YouTube previews
- AI suggestions with any OpenAI-compatible service
- User accounts, roles and OIDC sign-in

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8713 and sign in as admin.
3. Put your Lidarr address and API key and a Last.fm API key in the settings, then start discovering.

## Before you install

Before you install: Sonobarr needs Lidarr and a free Last.fm API key. The admin password is made on the first start. It is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
