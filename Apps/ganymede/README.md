---
site: https://github.com/Zibbp/ganymede
source: https://github.com/Zibbp/ganymede
screenshots: [Player with chat]
keywords: [Twitch, VOD, live stream, archive, chat replay, recorder, streamer, video archiver]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: REQUIRE_LOGIN
    group: Sign-in
    default: "false"
    description: >-
      Set to true so people must sign in to watch anything.
  - name: SHOW_SSO_LOGIN_BUTTON
    group: Sign-in
    default: "true"
    description: >-
      Set to false to hide the SSO sign-in button.
  - name: FORCE_SSO_AUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true so people can only sign in with SSO (OAuth).
  - name: OAUTH_ENABLED
    group: Sign in with OAuth
    default: "false"
    description: >-
      Set to true to sign in with your own OIDC provider (Authentik, Pocket ID, Keycloak ...).
  - name: OAUTH_PROVIDER_URL
    group: Sign in with OAuth
    default: ""
    description: >-
      Address of the OIDC provider.
  - name: OAUTH_CLIENT_ID
    group: Sign in with OAuth
    default: ""
    description: >-
      OAuth client ID.
  - name: OAUTH_CLIENT_SECRET
    group: Sign in with OAuth
    default: ""
    description: >-
      OAuth client secret.
  - name: OAUTH_REDIRECT_URL
    group: Sign in with OAuth
    default: ""
    description: >-
      http://[ZIMAOS-IP-ADDRESS]:7658/api/v1/auth/oauth/callback, with your ZimaOS IP.
  - name: MAX_VIDEO_DOWNLOAD_EXECUTIONS
    group: Downloads
    default: "2"
    description: >-
      Most videos downloaded at the same time.
  - name: MAX_VIDEO_CONVERT_EXECUTIONS
    group: Downloads
    default: "3"
    description: >-
      Most videos converted at the same time.
  - name: MAX_CHAT_DOWNLOAD_EXECUTIONS
    group: Downloads
    default: "3"
    description: >-
      Most chats downloaded at the same time.
  - name: MAX_CHAT_RENDER_EXECUTIONS
    group: Downloads
    default: "2"
    description: >-
      Most chat videos rendered at the same time.
  - name: MAX_VIDEO_SPRITE_THUMBNAIL_EXECUTIONS
    group: Downloads
    default: "2"
    description: >-
      Most sprite thumbnail jobs at the same time.
  - name: LIVE_ARCHIVE_STALL_TIMEOUT_SECONDS
    group: Downloads
    default: "180"
    description: >-
      Seconds without new data before a live archive counts as stalled.
  - name: DISABLE_LIVE_ARCHIVE_STALL_CHECK
    group: Downloads
    default: "false"
    description: >-
      Set to true to turn off the stalled live archive check.
  - name: CDN_URL
    group: Server
    default: ""
    description: >-
      Address of another server that serves the video folder. Blank lets Ganymede serve it.
  - name: SKIP_CHOWN
    group: Server
    default: "false"
    description: >-
      Set to true when the video folder is on a network share that doesn't allow changing owners.
  - name: DEBUG
    group: Logs
    default: "false"
    description: >-
      Set to true for debug logs.
---

# Ganymede

Ganymede archives Twitch videos and live streams to your server, together with their chat. You watch them later in its web page with the chat replayed beside the video, and every archive also gets a rendered chat video so the files work without Ganymede. Watch channels and new VODs or live streams are saved by themselves. PostgreSQL runs inside the same container.

## Features

- Archive Twitch VODs, highlights, clips and live streams
- Chat replay beside the video, plus a rendered chat video
- Watch channels: save new VODs and go live automatically
- Quality, chapters, muted segments and sprite thumbnails
- Several users, playlists, progress tracking
- Plain files and folders you can use without Ganymede

## How to use

1. Set TWITCH_CLIENT_ID and TWITCH_CLIENT_SECRET before installing.
2. Open Ganymede and sign in with admin / ganymede, then change the password.
3. Add a channel or paste a VOD link under Archive.

## Before you install

**You need a Twitch application.** Make one at https://dev.twitch.tv/console/apps (any name, redirect address `http://localhost`, category Application Integration) and put its client ID and secret in `TWITCH_CLIENT_ID` and `TWITCH_CLIENT_SECRET`. Without them Ganymede can't fetch anything from Twitch.

The first start takes about 3 minutes while the built-in PostgreSQL is set up. Then open `http://[ZIMAOS-IP-ADDRESS]:7658` and sign in with **admin** / **ganymede**, upstream's default, and change the password right away. Archives are saved in `/DATA/Media/Ganymede` (it can grow to many GB); the database, config and logs are in the app's data folder. Sign-in rules, OAuth and download limits are in the Variables tab.
