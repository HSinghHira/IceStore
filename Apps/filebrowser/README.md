---
site: https://filebrowser.org
source: https://github.com/filebrowser/filebrowser
screenshots: [File list, Text editor, User management]
keywords: [file manager, files, upload, share links, web file browser, file sharing, Google Drive, Dropbox, Windows Explorer]
services:
  - { name: File Browser, path: /, icon: globe }
variables:
  - name: FB_BASE_URL
    group: Server
    default: ""
    description: >-
      A sub-path when File Browser sits behind a reverse proxy, like /files.
  - name: FB_TOKEN_EXPIRATION_TIME
    group: Sign-in
    default: "2h"
    description: >-
      How long people stay signed in, like 2h or 24h.
  - name: FB_NOAUTH
    group: Sign-in
    default: "false"
    description: >-
      Set to true before the first start to skip the sign-in page. Anyone who
      can open the page then has full access. Works only on a new database.
  - name: FB_USERNAME
    group: Sign-in
    default: "admin"
    description: >-
      Name of the first user, made on the first start only.
  - name: FB_DISABLE_THUMBNAILS
    group: Features
    default: "false"
    description: >-
      Set to true to stop making image thumbnails.
  - name: FB_DISABLE_PREVIEW_RESIZE
    group: Features
    default: "false"
    description: >-
      Set to true to show full-size images in previews.
  - name: FB_DISABLE_EXEC
    group: Features
    default: "true"
    description: >-
      Set to false to turn on the Command Runner, which runs shell commands
      on the server. Keep it off unless you trust every user.
  - name: FB_IMAGE_PROCESSORS
    group: Features
    default: "4"
    description: >-
      How many images are resized at the same time.
  - name: FB_CACHE_DIR
    group: Features
    default: ""
    description: >-
      A folder to keep resized images in, like /database/cache. Empty means no cache.
---

# File Browser

File Browser is a file manager in your web browser. Upload, download, move, rename, preview and edit the files on your server, and share them with a link. It opens on your /DATA folder.

## Features

- Upload, download, copy, move, rename and delete files and folders
- Preview photos, videos, music and PDFs, and edit text files
- Share links with an expiry date and an optional password
- Several users, each with their own folder and rights
- Search, archive downloads (zip, tar.gz) and light or dark theme

## How to use

1. Open the app's logs and find the line "User 'admin' initialized with randomly generated password".
2. Open File Browser and sign in as admin with that password.
3. Change the password under Settings, then browse your files.

## Before you install

File Browser makes the `admin` user on its first start and prints a random password **once** in the app's logs, on the line "User 'admin' initialized with randomly generated password". Copy it right away; if you lose it, delete `/DATA/AppData/filebrowser/database/filebrowser.db` and restart to get a new one. The app shows your whole `/DATA` folder and runs as root so it can change any file there, so give other users their own folder under Settings > User Management. More settings are in the Variables tab and are added in the app settings.
