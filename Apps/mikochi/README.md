---
source: https://github.com/zer0tonin/Mikochi
keywords: [file browser, files, streaming, file manager]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      User name for signing in.
  - name: PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password. Blank means one is made and printed in the
      log.
  - name: DIRECTORY_COMPRESSION
    group: Downloads
    default: "targz"
    description: >-
      How folders download: targz or tar.
  - name: JWT_SECRET
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept.
---

# Mikochi

Mikochi is a small, fast web file browser for your server. Browse your folders, search them with fuzzy search, upload files, make folders, rename and delete, and download single files or whole folders as .tar.gz. It can also make streaming links for videos and music that play in VLC or mpv.

## Features

- Browse folders on your server
- Fuzzy search
- Upload, rename, delete and make folders
- Download folders as .tar.gz
- Streaming links for VLC and mpv
- Light web page, fast Go server

## How to use

1. Open the app and sign in with the user and password from the app log.
2. Browse /DATA.
3. Use the stream button to get a link for VLC.

## Before you install

Mikochi shows all of /DATA, and anyone who signs in can delete files there.
