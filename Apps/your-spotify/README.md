---
site: https://github.com/Yooooomi/your_spotify
source: https://github.com/linuxserver/docker-your_spotify
screenshots: [Home]
keywords: [spotify, music statistics, listening history, spotify wrapped, last.fm, music, stats]
variables:
  - name: SPOTIFY_API_DELAY_MS
    group: Spotify
    default: "2000"
    description: >-
      The wait between Spotify requests in milliseconds. Raise it if
      imports hit rate limits.
  - name: CORS
    group: Access
    default: ""
    description: >-
      Allowed web addresses, comma separated, or all. Blank uses APP_URL.
---

# Your Spotify

Your Spotify follows what you play on Spotify and turns it into statistics: top artists, songs and albums, listening time by day and hour, and how your taste changes over time. Import your full history from Spotify's privacy export to go back years. This app runs it with its MongoDB database inside, so it is one app with one folder.

## Features

- Top songs, artists and albums for any time range
- Listening time by day, hour and month
- Import your full history from Spotify
- Several users and shared statistics
- MongoDB built in

## How to use

1. Make an app in the Spotify developer dashboard (developer.spotify.com).
2. Give it the Redirect URI APP_URL/api/oauth/spotify/callback, like https://music.example.com/api/oauth/spotify/callback.
3. Set APP_URL, SPOTIFY_PUBLIC and SPOTIFY_SECRET, then install and sign in with Spotify.

## Before you install

Before you install, replace [ZIMAOS-IP-ADDRESS] in APP_URL. Spotify only accepts https addresses for sign-in, so point a reverse proxy or tunnel with your domain at port 8541 and use that https address. Make an app at developer.spotify.com and copy its Client ID and secret into SPOTIFY_PUBLIC and SPOTIFY_SECRET. In that Spotify app, add the Redirect URI APP_URL/api/oauth/spotify/callback. On x86 servers the built-in MongoDB needs a processor with AVX.
