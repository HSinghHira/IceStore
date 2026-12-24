---
site: https://invidious.io
source: https://github.com/iv-org/invidious
screenshots: [Video player, Video page with description, Subscriptions, Preferences]
keywords: [youtube, video, privacy, no ads, front-end, subscriptions, YouTube, Piped, NewPipe, FreeTube]
services:
  - { name: Invidious, path: /, icon: globe }
variables:
  - name: INVIDIOUS_REGISTRATION_ENABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false so nobody else can register.
  - name: INVIDIOUS_LOGIN_ENABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to turn off accounts entirely.
  - name: INVIDIOUS_CAPTCHA_ENABLED
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to skip the captcha when people register and log in.
  - name: INVIDIOUS_ADMINS
    group: Sign-up and accounts
    default: ""
    description: >-
      Accounts that can change the instance's default settings, like
      ["alice"].
  - name: INVIDIOUS_ENABLE_USER_NOTIFICATIONS
    group: Sign-up and accounts
    default: "true"
    description: >-
      Set to false to turn off notifications for new videos.
  - name: INVIDIOUS_POPULAR_ENABLED
    group: Features
    default: "true"
    description: >-
      Set to false to hide the Popular page.
  - name: INVIDIOUS_STATISTICS_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to share usage numbers at /api/v1/stats.
  - name: INVIDIOUS_DISABLE_ABUSABLE_API
    group: Features
    default: "false"
    description: >-
      Set to true to turn off API endpoints that are easy to abuse.
  - name: INVIDIOUS_PLAYLIST_LENGTH_LIMIT
    group: Features
    default: "500"
    description: >-
      Most videos in one playlist.
  - name: INVIDIOUS_CHANNEL_THREADS
    group: Subscriptions
    default: "1"
    description: >-
      How many channels are checked for new videos at once.
  - name: INVIDIOUS_CHANNEL_REFRESH_INTERVAL
    group: Subscriptions
    default: "30m"
    description: >-
      How often subscribed channels are checked, like 30m or 2h.
  - name: INVIDIOUS_FEED_THREADS
    group: Subscriptions
    default: "1"
    description: >-
      How many subscription feeds are rebuilt at once.
  - name: INVIDIOUS_BANNER
    group: Look
    default: ""
    description: >-
      A message shown at the top of every page.
  - name: INVIDIOUS_FOOTER
    group: Look
    default: ""
    description: >-
      Your own footer text.
  - name: INVIDIOUS_HTTP_PROXY
    group: Network
    default: ""
    description: >-
      A proxy for the calls to YouTube, like {host: 192.168.1.5, port: 8080}.
  - name: INVIDIOUS_LOG_LEVEL
    group: Logs
    default: "Info"
    description: >-
      How much the log says: All, Trace, Debug, Info, Warn, Error, Fatal or
      Off.
---

# Invidious

Invidious is a private front-end for YouTube. Search and watch videos without ads, without a Google account and without being tracked. Subscriptions, playlists and watch history are kept in your own database. PostgreSQL and Invidious companion (which fetches the videos) run inside the container.

## Features

- No ads and no tracking; nothing ties you to a Google account
- Subscriptions with a feed of new videos, without a Google account
- Playlists, watch history and many player settings
- Import subscriptions from YouTube, NewPipe or FreeTube
- Audio-only mode, dark mode and many languages
- An API that apps like FreeTube, Clipious and Yattee can use

## How to use

1. Open Invidious from your dashboard.
2. Search for a video and press play. No account is needed.
3. To keep subscriptions, click Log in, then Register.
4. Import your YouTube subscriptions under Settings, then Import/export data.

## Before you install

Nothing has to be set. Change `localhost` in `PUBLIC_URL` to your ZimaOS IP, like `http://192.168.1.20:7471` (or your https domain behind a reverse proxy), so the links Invidious builds point to your server. The first start takes about a minute.

Anyone who can open the page can register; set `INVIDIOUS_REGISTRATION_ENABLED=false` after making your own account if you share the address. The settings in the Variables tab are Invidious' own (`INVIDIOUS_` plus the name in its [config example](https://github.com/iv-org/invidious/blob/master/config/config.example.yml)); add them in the app settings and restart the app.

YouTube changes often and sometimes blocks servers. When videos stop playing, an update of the image usually fixes it. This image runs on amd64 only.
