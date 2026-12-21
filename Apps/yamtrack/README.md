---
site: https://fuzzygrim.github.io/Yamtrack/
source: https://github.com/FuzzyGrim/Yamtrack
keywords: [media tracker, movies, tv shows, anime, games, books, Trakt]
screenshots: [Home, TV shows, Show details, Statistics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: URLS
    group: Address
    default: ""
    description: >-
      The addresses you open Yamtrack at, comma separated, like
      https://yamtrack.example.com. Needed behind a reverse proxy.
  - name: CSRF
    group: Address
    default: ""
    description: >-
      Extra trusted origins for forms, comma separated.
  - name: BASE_URL
    group: Address
    default: ""
    description: >-
      A sub path like /yamtrack when a reverse proxy serves it there.
  - name: SOCIAL_PROVIDERS
    group: Sign-in
    default: ""
    description: >-
      Sign-in providers to turn on, like allauth.socialaccount.providers.openid_connect.
  - name: SOCIALACCOUNT_PROVIDERS
    group: Sign-in
    default: ""
    description: >-
      The provider settings as JSON (client id, secret, server URL). See
      Yamtrack's OIDC docs.
  - name: REDIRECT_LOGIN_TO_SSO
    group: Sign-in
    default: "False"
    description: >-
      Send the login page straight to your single sign-on provider.
  - name: TMDB_API
    group: Media sources
    default: ""
    description: >-
      Your own TMDB key for movies and shows. Blank uses Yamtrack's key.
  - name: MAL_API
    group: Media sources
    default: ""
    description: >-
      Your own MyAnimeList client id.
  - name: IGDB_ID
    group: Media sources
    default: ""
    description: >-
      IGDB (Twitch) client id for games.
  - name: IGDB_SECRET
    group: Media sources
    default: ""
    description: >-
      IGDB (Twitch) client secret for games.
  - name: HARDCOVER_API
    group: Media sources
    default: ""
    description: >-
      Hardcover API key for books.
  - name: COMICVINE_API
    group: Media sources
    default: ""
    description: >-
      Comic Vine API key for comics.
  - name: BGG_API_TOKEN
    group: Media sources
    default: ""
    description: >-
      BoardGameGeek token for board games.
  - name: TMDB_LANG
    group: Media sources
    default: "en"
    description: >-
      Language for movie and show details, like en, de or fr-FR.
  - name: TRACK_TIME
    group: Features
    default: "True"
    description: >-
      Count the time you spend on media in statistics.
  - name: ADMIN_ENABLED
    group: Features
    default: "False"
    description: >-
      Turn on the Django admin pages.
  - name: SECRET
    group: Security
    default: ""
    description: >-
      Key that signs sign-ins. Leave blank: one is made on first start and
      kept in the db folder.
---

# Yamtrack

Yamtrack keeps track of everything you watch, read and play: movies, TV shows, anime, manga, games, books, comics and board games, with scores, progress and history.

## Features

- Track each TV season and every episode you watch
- Scores, status, progress, rewatches, dates and notes
- A calendar of upcoming releases, with an iCal link and notifications
- Lists you can share, statistics and custom entries
- Jellyfin, Plex and Emby sync, and imports from Trakt, Simkl, MyAnimeList, AniList and Kitsu

## How to use

1. Open Yamtrack and make your account.
2. Set REGISTRATION to False so no one else can.
3. Search for a show or game and add it to your list.

## Before you install

Yamtrack has no default login: make your account at http://[ZIMAOS-IP-ADDRESS]:7023 with Sign up, then set REGISTRATION to False. Upstream needs a separate Redis container; this image runs Redis inside the app, and makes its own secret key on first start instead of upstream's fixed one. Movies, shows and anime work right away with Yamtrack's built-in keys; games, books, comics and board games need your own free API keys (see Variables). Behind a reverse proxy, set URLS to your https address.
