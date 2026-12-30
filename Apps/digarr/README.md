---
source: https://github.com/iuliandita/digarr
screenshots: [Dashboard, Discover, Analytics, Genre]
keywords: [music discovery, Lidarr, ListenBrainz, Last.fm, recommendations, slskd, playlists, Lidify]
variables:
  - name: LIDARR_URL
    group: Lidarr
    default: ""
    description: >-
      Your Lidarr address, like http://[ZIMAOS-IP-ADDRESS]:8686.
  - name: LIDARR_API_KEY
    group: Lidarr
    default: ""
    description: >-
      Lidarr's API key, from Settings, General.
  - name: LISTENBRAINZ_USERNAME
    group: History
    default: ""
    description: >-
      Your ListenBrainz name.
  - name: LISTENBRAINZ_TOKEN
    group: History
    default: ""
    description: >-
      Your ListenBrainz token.
  - name: LASTFM_USERNAME
    group: History
    default: ""
    description: >-
      Your Last.fm name.
  - name: LASTFM_API_KEY
    group: History
    default: ""
    description: >-
      A Last.fm API key.
  - name: AI_PROVIDER
    group: AI
    default: ""
    description: >-
      anthropic, openai, gemini, ollama or openai-compatible.
  - name: AI_MODEL
    group: AI
    default: ""
    description: >-
      The model name your provider offers.
  - name: AI_API_KEY
    group: AI
    default: ""
    description: >-
      The API key for the AI provider.
  - name: AI_BASE_URL
    group: AI
    default: ""
    description: >-
      The address for ollama or an openai-compatible server.
  - name: DIGARR_DISABLE_REGISTRATION
    group: Accounts
    default: "true"
    description: >-
      Set false to let people make their own accounts.
  - name: DATABASE_URL
    group: Database
    default: ""
    description: >-
      An external PostgreSQL address. Leave empty for the built-in
      database.
---

# Digarr

Digarr is music discovery for your own library. It reads your listening history from ListenBrainz, Last.fm and your media server, suggests artists and albums you may like, and lets you approve them so they go to Lidarr or slskd. It can make playlists, use an AI model for ideas if you want, and work for several people with their own accounts.

## Features

- Suggestions from your listening history
- ListenBrainz, Last.fm and media servers
- Approve albums for Lidarr or slskd
- Playlists for connected services
- Optional AI suggestions
- Accounts for several people

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Open http://[ZIMAOS-IP-ADDRESS]:8736 and sign in as admin with that password.
3. Connect your listening history and Lidarr in the settings.

## Before you install

Digarr makes the admin password on the first start. It is in the CREDENTIALS box in the app log. More settings are in the Variables tab; add them in the app settings.
