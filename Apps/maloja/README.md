---
source: https://github.com/krateng/maloja
keywords: [scrobbling, music stats, listening history, music, Last.fm]
screenshots: [Start page with charts and pulse]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MALOJA_FORCE_PASSWORD
    group: Admin
    default: ""
    description: >-
      Sets the admin password on every start. Not set: Maloja
      makes one on the first start and prints it in the logs.
  - name: MALOJA_NAME
    group: General
    default: "Generic Maloja User"
    description: >-
      Your name, shown on the page.
  - name: MALOJA_TIMEZONE
    group: General
    default: "0"
    description: >-
      Your UTC offset in hours, used for daily and weekly
      stats.
  - name: MALOJA_WEEK_OFFSET
    group: General
    default: "0"
    description: >-
      First day of the week: 0 Sunday to 6 Saturday.
  - name: MALOJA_LASTFM_API_KEY
    group: Images
    default: ""
    description: >-
      Last.fm API key for artist and album images.
  - name: MALOJA_SPOTIFY_API_ID
    group: Images
    default: ""
    description: >-
      Spotify API client ID for images.
  - name: MALOJA_SPOTIFY_API_SECRET
    group: Images
    default: ""
    description: >-
      Spotify API client secret for images.
  - name: MALOJA_SCROBBLE_LASTFM
    group: Scrobbling
    default: "false"
    description: >-
      true also sends every scrobble on to Last.fm.
  - name: MALOJA_OTHER_MALOJA_URL
    group: Scrobbling
    default: ""
    description: >-
      Another Maloja server to read images from.
  - name: MALOJA_OTHER_MALOJA_API_KEY
    group: Scrobbling
    default: ""
    description: >-
      API key for that other Maloja server.
  - name: MALOJA_PARSE_REMIX_ARTISTS
    group: Scrobbling
    default: "false"
    description: >-
      true counts remix artists as extra artists.
  - name: MALOJA_DEFAULT_RANGE_STARTPAGE
    group: Display
    default: "year"
    description: >-
      Time range on the start page: alltime, year, month or
      week.
  - name: MALOJA_CHARTS_DISPLAY_TILES
    group: Display
    default: "false"
    description: >-
      true shows chart tiles.
  - name: MALOJA_TIME_FORMAT
    group: Display
    default: "%d. %b %Y %I:%M %p"
    description: >-
      How times are shown.
---

# Maloja

Maloja keeps a record of every song you listen to (scrobbles) and turns it into charts, top artists, pulse graphs and listening history, like Last.fm but on your own server. Send scrobbles from Navidrome, Jellyfin, Plex, multi-scrobbler, Pano Scrobbler or anything that speaks the Last.fm or ListenBrainz API, and import your old Last.fm, Spotify or ListenBrainz history.

## Features

- Charts, top artists, tracks and albums for any time range
- Pulse and performance graphs
- Works with Last.fm and ListenBrainz compatible scrobblers
- Import from Last.fm, Spotify, ListenBrainz and Libre.fm
- Artist and album images from Last.fm or Spotify
- Your data stays on your server

## How to use

1. Open the app's logs and copy the generated admin password.
2. Open the web page, go to the admin area and sign in.
3. Make an API key in the admin area and give it to your scrobbler.

## Before you install

The admin password is printed once in the logs on the first start (Generated password). Copy it then, or set MALOJA_FORCE_PASSWORD before you install.
