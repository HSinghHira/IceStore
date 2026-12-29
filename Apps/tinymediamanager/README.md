---
site: https://www.tinymediamanager.org/
source: https://github.com/jlesage/docker-tinymediamanager
screenshots: [Movies, Movie sets, TV shows]
keywords: [tinymediamanager, media manager, movies, tv shows, scraper, nfo, kodi]
variables:
  - name: WEB_AUTHENTICATION_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username for the web GUI.
  - name: WEB_AUTHENTICATION_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: DARK_MODE
    group: Desktop
    default: "0"
    description: >-
      Set to 1 for dark mode.
  - name: DISPLAY_WIDTH
    group: Desktop
    default: "1920"
    description: >-
      Width of the desktop in pixels.
  - name: DISPLAY_HEIGHT
    group: Desktop
    default: "1080"
    description: >-
      Height of the desktop in pixels.
  - name: KEEP_APP_RUNNING
    group: Desktop
    default: "0"
    description: >-
      Set to 1 to start the app again if it closes.
---

# tinyMediaManager

tinyMediaManager organises your movie and TV show files. It fetches posters, fanart and details from TMDB, IMDb and others, writes NFO files for Kodi, Jellyfin, Emby and Plex, and renames the files the way you like. This app runs it on your home server and shows it in a browser tab.

## Features

- Scrapes movies and TV shows
- Posters, fanart and trailers
- NFO files for Kodi, Jellyfin, Emby and Plex
- Renames files and folders
- Subtitle downloads
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8132 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add your movie and TV folders from /storage (your /DATA/Media folder) and update the library.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8132` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
