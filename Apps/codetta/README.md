---
site: https://github.com/gavndev/codetta
source: https://github.com/gavndev/codetta
screenshots: [Home, Album, Another album]
keywords: [music, tags, MusicBrainz, Discogs, beets, Picard, Subsonic, metadata]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CODETTA_USERNAME
    group: Account
    default: ""
    description: >-
      Make the account from here instead of the setup page. Needs
      CODETTA_PASSWORD.
  - name: CODETTA_PASSWORD
    group: Account
    default: ""
    description: >-
      The password for CODETTA_USERNAME.
  - name: CODETTA_AUTH
    group: Account
    default: "on"
    description: >-
      off turns the sign-in off. Only behind a proxy that asks for one.
  - name: CODETTA_ALLOWED_HOSTS
    group: Security
    default: ""
    description: >-
      Host names Codetta answers to, like 192.168.1.50 (blocks DNS
      rebinding).
  - name: CODETTA_MUSICBRAINZ
    group: Online
    default: ""
    description: >-
      on or off for MusicBrainz matching. Empty: chosen in the app.
  - name: CODETTA_DISCOGS
    group: Online
    default: ""
    description: >-
      on or off for Discogs. Empty: chosen in the app.
  - name: CODETTA_DISCOGS_TOKEN
    group: Online
    default: ""
    description: >-
      Your Discogs token.
  - name: CODETTA_ACOUSTID_USER_KEY
    group: Online
    default: ""
    description: >-
      Your AcoustID API key.
  - name: CODETTA_OFFLINE
    group: Online
    default: "off"
    description: >-
      on blocks every connection to the internet.
  - name: CODETTA_OIDC_ISSUER
    group: Sign-in
    default: ""
    description: >-
      Your OIDC provider issuer address.
  - name: CODETTA_OIDC_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      The OIDC client ID.
  - name: CODETTA_OIDC_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      The OIDC client secret.
---

# Codetta

Codetta is a music tag editor that runs on your server. Clean up artists, titles and covers, match whole albums on MusicBrainz or Discogs, rename and sort files into folders, then play the library in the browser or any Subsonic app.

## Features

- Edit tags for many tracks at once
- Match albums on MusicBrainz and Discogs, with cover art
- Identify tracks by sound with AcoustID
- Rename and sort files into folders
- An import inbox for new music
- Play in the browser or in Subsonic apps

## How to use

1. Open Codetta from the your dashboard and make your account.
2. Let it read your library in /DATA/Media/Music.
3. Pick an album and fix its tags, or match it on MusicBrainz.

## Before you install

Put your music in `/DATA/Media/Music`. Codetta can change those files (tags, names, folders), so keep a backup. Make your account on the first page; the setup page only works from your home network.
