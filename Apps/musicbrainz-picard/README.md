---
site: https://picard.musicbrainz.org/
source: https://github.com/jlesage/docker-musicbrainz-picard
keywords: [picard, musicbrainz, music tagger, tags, id3, cover art, mp3tag]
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

# MusicBrainz Picard

MusicBrainz Picard tags your music files from the MusicBrainz database. It recognises songs by their audio fingerprint, groups them into whole albums, adds cover art and renames and moves the files the way you like. This app runs it on your home server and shows it in a browser tab.

## Features

- Finds the right tags from MusicBrainz
- Recognises songs by AcoustID fingerprint
- Album-based tagging
- Adds cover art
- Renames and moves files with your own pattern
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8129 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add folders from /storage (your /DATA/Media folder), then click Cluster and Lookup.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8129` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. Your /DATA/Media folder is shared with the app as /storage.
