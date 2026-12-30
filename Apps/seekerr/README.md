---
source: https://github.com/lightglitch/seekerr
screenshots: [Status, History, Global filters, Lists]
keywords: [Radarr, Sonarr, lists, MDBList, Trakt, Letterboxd, arr, Listrr]
variables:
  - name: SEEKERR_WEB_HOSTS
    group: Web
    default: ""
    description: >-
      Only behind a proxy: the name you gave the web page, like
      seekerr.example.com.
  - name: UMASK
    group: Files
    default: "022"
    description: >-
      Permissions of new files.
---

# Seekerr

Seekerr reads lists from MDBList, TMDB, Trakt, Letterboxd, AniList and RSS feeds, checks each title's ratings, drops the ones that do not pass your filters and adds the rest to Radarr and Sonarr every few hours. It can tell you what it added on Discord, Gotify, Slack or Telegram.

## Features

- Lists from MDBList, TMDB, Trakt, Letterboxd and more
- Rating, year, genre and language filters
- Adds to Radarr and Sonarr
- Dry run to see what would be added
- Notifications on Discord, Gotify, Slack and Telegram
- Web page for settings and history

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8741.
2. Add your Radarr and Sonarr, an MDBList key and your lists.
3. Run a dry run, then let it import on its schedule.

## Before you install

The web page has no sign-in by default. Keep it on your home network. More settings are in the Variables tab; add them in the app settings.
