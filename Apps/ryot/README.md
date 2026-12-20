---
source: https://github.com/IgnisDa/ryot
keywords: [media tracker, movies, tv shows, books, games, workouts, fitness, Trakt, Goodreads]
screenshots: [My movies, Show details, Measurements, Exercises]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: GraphQL API, path: /backend/graphql, icon: code }
variables:
  - name: MOVIES_AND_SHOWS_TMDB_ACCESS_TOKEN
    group: Providers
    default: ""
    description: >-
      Needed for movies and shows. Get a free read access token at
      themoviedb.org under Settings, API.
  - name: MOVIES_AND_SHOWS_TVDB_API_KEY
    group: Providers
    default: ""
    description: >-
      A TVDB API key, for shows from TVDB.
  - name: VIDEO_GAMES_TWITCH_CLIENT_ID
    group: Providers
    default: ""
    description: >-
      Needed for video games (IGDB). Make an app at dev.twitch.tv.
  - name: VIDEO_GAMES_TWITCH_CLIENT_SECRET
    group: Providers
    default: ""
    description: >-
      The client secret of that Twitch app.
  - name: VIDEO_GAMES_GIANT_BOMB_API_KEY
    group: Providers
    default: ""
    description: >-
      A GiantBomb API key, for games from GiantBomb.
  - name: BOOKS_GOOGLE_BOOKS_API_KEY
    group: Providers
    default: ""
    description: >-
      A Google Books API key, for books from Google Books.
  - name: BOOKS_HARDCOVER_API_KEY
    group: Providers
    default: ""
    description: >-
      A Hardcover API key, for books from Hardcover.
  - name: BOOKS_OPENLIBRARY_COVER_IMAGE_SIZE
    group: Providers
    default: "M"
    description: >-
      Open Library cover size: S, M or L.
  - name: PODCASTS_LISTENNOTES_API_TOKEN
    group: Providers
    default: ""
    description: >-
      A Listen Notes token, for podcasts from Listen Notes.
  - name: MUSIC_SPOTIFY_CLIENT_ID
    group: Providers
    default: ""
    description: >-
      A Spotify app's client ID, for music.
  - name: MUSIC_SPOTIFY_CLIENT_SECRET
    group: Providers
    default: ""
    description: >-
      That Spotify app's client secret.
  - name: COMIC_BOOK_METRON_USERNAME
    group: Providers
    default: ""
    description: >-
      Your Metron user name, for comic books.
  - name: COMIC_BOOK_METRON_PASSWORD
    group: Providers
    default: ""
    description: >-
      Your Metron password.
  - name: ANIME_AND_MANGA_MAL_CLIENT_ID
    group: Import
    default: ""
    description: >-
      A MyAnimeList client ID, needed to import from MyAnimeList.
  - name: SERVER_IMPORTER_TRAKT_CLIENT_ID
    group: Import
    default: ""
    description: >-
      A Trakt client ID, needed only to import by Trakt user name or public
      list (not for ZIP exports).
  - name: USERS_DISABLE_LOCAL_AUTH
    group: Users
    default: "false"
    description: >-
      Set true to turn off user name and password sign-in (OpenID Connect
      only).
  - name: USERS_TOKEN_VALID_FOR_DAYS
    group: Users
    default: "90"
    description: >-
      How many days you stay signed in.
  - name: SERVER_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The client ID from your OpenID Connect server.
  - name: SERVER_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The client secret from your OpenID Connect server.
  - name: SERVER_OIDC_ISSUER_URL
    group: Sign-in
    default: ""
    description: >-
      Your OpenID Connect server, like https://auth.example.com. Needs
      FRONTEND_URL set to the address you open Ryot at.
  - name: FRONTEND_OIDC_BUTTON_LABEL
    group: Sign-in
    default: "Continue with OpenID Connect"
    description: >-
      The text on the sign-in button.
  - name: SERVER_SMTP_SERVER
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com, for reminder emails.
  - name: SERVER_SMTP_USER
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: SERVER_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: SERVER_SMTP_MAILBOX
    group: Email
    default: "Ryot <no-reply@ryot.io>"
    description: >-
      Who the emails come from.
  - name: NOTIFICATIONS_ALLOW_PRIVATE_NETWORKS
    group: Notifications
    default: "false"
    description: >-
      Set true to send notifications to Gotify, ntfy or Apprise on your home
      network. Only when you trust every account in Ryot.
  - name: FILE_STORAGE_S3_URL
    group: File storage
    default: ""
    description: >-
      An S3 server for uploaded images (like MinIO or Garage on ZimaOS).
      Without S3, image uploads are off.
  - name: FILE_STORAGE_S3_BUCKET_NAME
    group: File storage
    default: ""
    description: >-
      The bucket name.
  - name: FILE_STORAGE_S3_ACCESS_KEY_ID
    group: File storage
    default: ""
    description: >-
      The S3 access key.
  - name: FILE_STORAGE_S3_SECRET_ACCESS_KEY
    group: File storage
    default: ""
    description: >-
      The S3 secret key.
  - name: FILE_STORAGE_S3_REGION
    group: File storage
    default: "us-east-1"
    description: >-
      The S3 region.
  - name: SCHEDULER_FREQUENT_CRON_JOBS_SCHEDULE
    group: Advanced
    default: "every 5 minutes"
    description: >-
      How often integrations sync, in plain English.
  - name: SCHEDULER_INFREQUENT_CRON_JOBS_SCHEDULE
    group: Advanced
    default: "every midnight"
    description: >-
      When the calendar is refreshed and old data cleaned up.
  - name: SERVER_MAX_FILE_SIZE_MB
    group: Advanced
    default: "70"
    description: >-
      The biggest upload, in MB.
  - name: SERVER_PROGRESS_UPDATE_THRESHOLD
    group: Advanced
    default: "2"
    description: >-
      Hours before the same item can be marked as started again.
  - name: FRONTEND_DASHBOARD_MESSAGE
    group: Advanced
    default: ""
    description: >-
      A message shown on everyone's dashboard.
  - name: DISABLE_TELEMETRY
    group: Advanced
    default: "false"
    description: >-
      Set true to stop sending anonymous usage data to the Ryot developer.
  - name: SERVER_ADMIN_ACCESS_TOKEN
    group: Advanced
    default: ""
    description: >-
      The token for Ryot's admin API. Empty means the one made on first
      start (in the CREDENTIALS box).
  - name: SERVER_PRO_KEY
    group: Advanced
    default: ""
    description: >-
      A Ryot Pro key, if you bought one.
---

# Ryot

Ryot (Roll Your Own Tracker) keeps track of everything you watch, read, play and lift. Log movies, shows, anime, books, audiobooks, podcasts, video games and workouts, and see your history and stats. PostgreSQL is built in, so it is one container with nothing else to set up.

## Features

- Movies, shows, anime, manga, books, audiobooks, podcasts, games and visual novels
- Workouts and body measurements, with exercises and templates
- Import from Trakt, Goodreads, MyAnimeList, Jellyfin, Plex and more
- Live progress from Jellyfin, Plex, Emby, Kodi and Audiobookshelf
- Calendar of upcoming episodes, reminders and notifications
- Several users, with OpenID Connect sign-in

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in FRONTEND_URL with your ZimaOS IP.
2. Start the installation, then open Ryot at http://[ZIMAOS-IP-ADDRESS]:7039 right away.
3. Make your account. The first account becomes the admin.
4. Search for a movie, book or game and mark it as seen.

## Before you install

Ryot has no default login: the first account made becomes the admin, so make yours right after installing. Then set USERS_ALLOW_REGISTRATION to false if nobody else should sign up.

Movies and shows need a free TMDB access token and video games need a Twitch client ID and secret; without them those searches stay empty. Books, anime, podcasts and music work out of the box. Add the tokens in the app settings (see Variables).

Each install makes its own SERVER_ADMIN_ACCESS_TOKEN on first start; it is in the app's logs (the box marked CREDENTIALS) and in `/DATA/AppData/ryot/data/secrets.env`. Ryot sends anonymous usage data to its developer; set DISABLE_TELEMETRY=true to stop it.
