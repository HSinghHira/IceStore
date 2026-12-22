---
name: WatchParty
site: https://www.watchparty.me
source: https://github.com/howardchung/watchparty
screenshots: [A room with chat, Watching together]
keywords: [watch together, watch party, video sync, screen sharing, video chat, youtube, Teleparty, rabb.it]
services:
  - { name: Website, path: /, icon: globe }
variables:
  - name: YOUTUBE_API_KEY
    group: Features
    default: ""
    description: >-
      A YouTube Data API v3 key from the Google Cloud console. Without it the
      search box can't search YouTube (YouTube links still play).
  - name: OPENSUBTITLES_KEY
    group: Features
    default: ""
    description: An OpenSubtitles API key, so people can search for subtitles.
  - name: ROOM_CAPACITY
    group: Rooms
    default: "0"
    description: The most people in one room. 0 means no limit.
  - name: CUSTOM_TURN_URL
    group: Video chat and screen sharing
    default: turn:78.46.221.83:3478
    description: >-
      The TURN server that relays video chat and screen sharing when two
      people can't connect directly. The default is upstream's public one;
      put your own here (for example IceStore's coturn) if you like.
  - name: CUSTOM_TURN_USERNAME
    group: Video chat and screen sharing
    default: username
    description: The username for that TURN server.
  - name: CUSTOM_TURN_CREDENTIAL
    group: Video chat and screen sharing
    default: password
    description: The password for that TURN server.
  - name: STATS_KEY
    group: Admin
    default: ""
    description: >-
      A secret word that lets you open the server stats page. Leave blank to
      keep it closed.
  - name: DATABASE_URL
    group: Admin
    default: ""
    description: >-
      A PostgreSQL address (postgresql://user:password@host:5432/db) with
      upstream's sql/schema.sql loaded, so rooms are kept across restarts.
      Without it rooms live in memory.
  - name: REDIS_URL
    group: Admin
    default: ""
    description: A Redis address (host:6379) for usage statistics.
---

# WatchParty

A website for watching videos together. Make a room, share its link, and every play, pause and seek is synced for everyone in the room.

## Features

- Plays, pauses and seeks are synced for everyone in the room
- YouTube videos, video files on the internet (anything reachable over HTTP), `.m3u8` (HLS) streams and magnet links (WebTorrent)
- Stream a file from your own computer, converted in the browser (WebCodecs) when it can't play it
- Screen sharing: a whole screen, a browser tab or an app
- Text chat and video chat
- Rooms made on demand, with no sign-in

## How to use

1. Open the app from your dashboard, or go to `http://[ZIMAOS-IP-ADDRESS]:7335`.
2. Click the button to make a new room.
3. Share the room's address with your friends.
4. Paste a video link, or pick a file or screen share, and press play.

## Before you install

Nothing needs setting, and there is no sign-in: this build leaves out the hosted watchparty.me login, which upstream says gives every feature without an account, so anyone who can open the app can make rooms. Browsers only allow screen sharing, video chat and the camera on HTTPS pages, so for those put the app behind a reverse proxy or tunnel with HTTPS; video links play in sync over plain http too. Friends outside your home network need it reachable from the internet the same way. The shared virtual browser of the hosted site needs cloud servers and is not set up here. Rooms live in memory unless you set `DATABASE_URL`. Nine more settings are in the Variables tab and are added in the app settings.
