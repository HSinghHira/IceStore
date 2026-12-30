---
source: https://github.com/fisherd80/Listarr
screenshots: [Lists, Activity, Create list, Filters]
keywords: [Radarr, Sonarr, TMDB, lists, import, arr, discovery, Listrr]
variables:
  - name: LOG_LEVEL
    group: Other
    default: "INFO"
    description: >-
      INFO, DEBUG, WARNING or ERROR.
  - name: SECURE_COOKIES
    group: Other
    default: "false"
    description: >-
      Set true behind an https reverse proxy.
---

# Listarr

Listarr finds movies and TV shows on TMDB and adds them to Radarr and Sonarr in bulk. Make lists from genres, keywords, ratings, years and trending titles, preview what would be added, and run them on a schedule. A dashboard shows what each run imported.

## Features

- TMDB lists by genre, keyword and rating
- Bulk import to Radarr and Sonarr
- Preview before import
- Scheduled runs
- Import history
- Setup wizard with sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8748 and make your account.
2. Add a TMDB API key and your Radarr and Sonarr.
3. Make a list and preview it.

## Before you install

More settings are in the Variables tab; add them in the app settings.
