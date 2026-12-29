---
site: https://github.com/iongpt/boxarr
source: https://github.com/iongpt/boxarr
screenshots: [Dashboard, Weekly box office]
keywords: [box office, Radarr, movies, arr, automation, Plex, Jellyfin]
---

# Boxarr

Boxarr reads the weekly box office charts and checks each film against your Radarr library. It can add the hits you are missing with your quality profile, so your media server always has what people are watching now, without anyone having to ask.

## Features

- Weekly box office charts, matched against your Radarr library
- Adds missing films to Radarr by itself, or lets you pick
- Filters by genre and rating, with your Radarr quality profile and root folder
- Optional streaming charts as well as cinemas
- History of past weeks, with how many films matched
- A setup wizard, no database needed

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8583 in your browser.
2. Type your Radarr address and API key in the setup wizard.
3. Pick a quality profile and root folder, and turn automatic adding on or off.
4. Click Update Last Week to load the first chart.

## Before you install

Boxarr has no login. Keep it on your home network. Use your ZimaOS address for Radarr, not localhost.
