---
site: https://github.com/DjLeChuck/kinoshelf
source: https://github.com/DjLeChuck/kinoshelf
screenshots: [Films library, Arrivals, Collections, System health]
keywords: [media manager, rename, TMDB, NFO, Plex, Jellyfin, Kodi, tinyMediaManager, FileBot]
variables:
  - name: TMDB_API_KEY
    group: TMDB
    default: ""
    description: >-
      Your TMDB key
  - name: KINOSHELF_LOCALE
    group: Server
    default: "en"
    description: >-
      Language of the page (en or fr).
  - name: KINOSHELF_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      Public address when Kinoshelf is behind a reverse proxy.
  - name: KINOSHELF_TRUST_PROXY
    group: Server
    default: ""
    description: >-
      Set when a reverse proxy in front adds TLS.
---

# Kinoshelf

Kinoshelf identifies the films and series in your folders with TMDB, renames them the way Plex, Jellyfin and Kodi like, and writes NFO files and artwork next to them. New downloads wait in Arrivals until you check the match, and nothing is moved until you say so.

## Features

- Matches films and episodes with TMDB, tuned on real file names
- Renames and files them by move, copy or hardlink
- NFO files, posters, fanart and logos for Plex, Jellyfin and Kodi
- Arrivals queue for files it could not place with confidence
- Missing episodes, collections, history and undo
- Health checks, logs and maintenance on a System page

## How to use

1. Get a free TMDB API key at https://www.themoviedb.org/settings/api
2. Open http://[ZIMAOS-IP-ADDRESS]:8591 and type your TMDB key on the welcome page. Save the API key it makes for you.
3. In Settings, add your film and series libraries and your downloads folder from /DATA.
4. Open Libraries and click Update from source.

## Before you install

The API key from the welcome page is your password. Keep it somewhere safe. Your whole /DATA folder is shared with Kinoshelf. Put downloads and libraries on the same disk to use hardlinks. More settings are in the Variables tab; add them in the app settings.
