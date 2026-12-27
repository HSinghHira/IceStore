---
site: https://docs.puddletag.net/
source: https://github.com/jlesage/docker-puddletag
screenshots: [Tag editor]
keywords: [puddletag, tag editor, music tags, id3, mp3tag, flac]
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

# puddletag

puddletag is an audio tag editor that shows your music as a spreadsheet. Edit tags for many files at once, rename files from tags or tags from file names, and fill in details from MusicBrainz or Discogs. This app runs it on your home server and shows it in a browser tab.

## Features

- Spreadsheet view of all your tags
- Edit many files at once
- Rename files from tags and back
- Lookups from MusicBrainz and Discogs
- MP3, FLAC, Ogg and MP4 tags
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8131 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open a folder from /storage (your /DATA/Media folder) and edit the tags.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8131` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
