---
site: https://docs.movary.org
source: https://github.com/leepeuker/movary
screenshots: [Dashboard, Sign in]
keywords: [movies, film diary, watch history, Trakt, Letterboxd, Plex, Jellyfin, statistics]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: TMDB_API_KEY
    group: Movies
    default: ""
    description: >-
      Your TMDB API key. You can also set it in the web page.
  - name: APPLICATION_URL
    group: Web
    default: ""
    description: >-
      The public address of Movary, for email links and webhooks.
  - name: TIMEZONE
    group: Web
    default: "UTC"
    description: >-
      The time zone. Blank uses the container time zone.
  - name: ENABLE_REGISTRATION
    group: Accounts
    default: "0"
    description: >-
      1 lets anyone sign up.
  - name: REGISTRATION_DEFAULT_USER_ENABLED
    group: Accounts
    default: "0"
    description: >-
      1 turns new sign-ups on right away instead of waiting for an admin.
  - name: EMAIL_ENABLED
    group: Email
    default: "0"
    description: >-
      1 turns on email. Set SMTP_HOST, SMTP_PORT, SMTP_FROM_ADDRESS and
      the other SMTP settings too.
  - name: PLEX_IDENTIFIER
    group: Media servers
    default: ""
    description: >-
      A random value that turns on Plex sign-in.
  - name: JELLYFIN_DEVICE_ID
    group: Media servers
    default: ""
    description: >-
      A random value that turns on Jellyfin sign-in.
  - name: LOG_LEVEL
    group: Logs
    default: "warning"
    description: >-
      How much Movary writes to its log.
---

# Movary

Movary is a self-hosted movie diary. Log and rate what you watch, import your history from Trakt, Letterboxd, Netflix, Plex or Jellyfin, and see statistics about your favourite actors, directors and genres.

## Features

- Log and rate every movie you watch
- Watchlist and personal statistics
- Import from Trakt, Letterboxd and Netflix
- Scrobble from Plex, Jellyfin, Emby and Kodi
- Movie data and posters from TMDB
- Several users with their own diaries

## How to use

1. Open Movary and create the first account on the setup page.
2. Add your TMDB API key under Settings, Integrations.
3. Log a movie or import your history.

## Before you install

Create the first account right after the install. Movie data needs a free TMDB API key, which you add in the web page or as TMDB_API_KEY. The application secret is made for each install.
