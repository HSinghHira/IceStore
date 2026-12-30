---
site: https://github.com/DerAachener/blackbriar
source: https://github.com/DerAachener/blackbriar
screenshots: [Dashboard]
keywords: [Plex, cleanup, watchlist, ratings, Seerr, Sonarr, Radarr, Tautulli, Maintainerr]
variables:
  - name: PLEX_URL
    group: Plex
    default: ""
    description: >-
      Plex server address such as http://192.168.1.10:32400
  - name: PLEX_TOKEN
    group: Plex
    default: ""
    description: >-
      The Plex owner's token.
  - name: SEERR_URL
    group: Seerr
    default: ""
    description: >-
      Seerr address.
  - name: SEERR_API_KEY
    group: Seerr
    default: ""
    description: >-
      Seerr API key.
  - name: RADARR_URL
    group: Radarr
    default: ""
    description: >-
      Radarr address.
  - name: RADARR_API_KEY
    group: Radarr
    default: ""
    description: >-
      Radarr API key.
  - name: SONARR_URL
    group: Sonarr
    default: ""
    description: >-
      Sonarr address.
  - name: SONARR_API_KEY
    group: Sonarr
    default: ""
    description: >-
      Sonarr API key.
  - name: TMDB_API_KEY
    group: Metadata
    default: ""
    description: >-
      Key from themoviedb.org.
  - name: TELEGRAM_BOT_TOKEN
    group: Telegram
    default: ""
    description: >-
      Telegram bot token.
  - name: TELEGRAM_CHAT_ID
    group: Telegram
    default: ""
    description: >-
      The Telegram chat that gets messages.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Mail server for sending.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      Mail server port 465 or 587.
  - name: MAIL_USER
    group: Email
    default: ""
    description: >-
      Mail user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail password.
  - name: MAIL_FROM
    group: Email
    default: ""
    description: >-
      Sender address.
  - name: PUBLIC_URL
    group: Network
    default: ""
    description: >-
      The https address people use from outside for links in
      emails.
  - name: SYNC_INTERVAL_SECONDS
    group: Sync
    default: "300"
    description: >-
      Seconds between two syncs.
  - name: AUTH_RESET
    group: Sign-in
    default: ""
    description: >-
      Set to 1 for one start to remove the password and sign-ins
      after a forgotten password.
---

# Blackbriar

Blackbriar is a companion for people who share their Plex server with friends and family. It tracks who is watching what, every watchlist and every Seerr request, and reads the ratings of all users. A title shows up as safe to delete only when nobody is watching it, nobody has it on a watchlist and everyone who asked for it has watched it. It can also email people when what they asked for arrives.

## Features

- Cleanup list of titles that are safe to delete
- Deleting together with Radarr, Sonarr and Seerr, off until you turn it on
- Live sessions, watch history and statistics for every user
- Ratings from every Plex user, not just the owner
- Emails when a title arrives, a newsletter and reminders
- Free space forecast and notices about seasons and duplicates

## How to use

1. Open the Blackbriar log in ZimaOS and copy the setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8617 in your browser and type the setup code.
3. Sign in with the Plex account that owns the server.
4. Add Seerr, Radarr and Sonarr in Settings.

## Before you install

The setup code is only in the app's log. It stays valid until the first sign-in works. Deleting is turned off until you allow it under Settings, Library. More settings are in the Variables tab; add them in the app settings.
