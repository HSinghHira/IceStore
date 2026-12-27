---
source: https://github.com/TobySuch/Shifter
screenshots: [Uploading two files as one zip, A finished upload with its link]
keywords: [file sharing, upload, download link, transfer, WeTransfer, expiring links]
variables:
  - name: UPLOAD_CHUNK_SIZE
    group: Uploads
    default: "8388608"
    description: >-
      Uploads are sent in chunks of this many bytes. Keep it below any
      reverse proxy body limit.
  - name: UPLOAD_TIMEOUT
    group: Uploads
    default: "300"
    description: >-
      Seconds each chunk may take.
  - name: CHUNKED_UPLOAD_MAX_AGE_HOURS
    group: Uploads
    default: "24"
    description: >-
      Unfinished uploads older than this many hours are deleted.
  - name: GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      Server worker processes.
  - name: GUNICORN_THREADS
    group: Server
    default: "8"
    description: >-
      Threads per worker. Workers times threads is how many downloads can
      run at once.
  - name: DJANGO_LOG_LEVEL
    group: Server
    default: "INFO"
    description: >-
      How much to log: DEBUG, INFO, WARNING or ERROR.
---

# Shifter

Shifter is a simple file sharing app. Upload one file or several (they are zipped together), pick when the link expires, and send it to anyone; they download with no account. Users and admins sign in, so only your people can upload.

## Features

- Drag and drop uploads, with several files zipped into one download
- Download links that expire when you choose
- Large files sent in chunks, so big uploads don't time out
- Several users, with an admin who invites or adds them
- A list of your files, with delete and copy link
- SQLite by default, so it is one small app

## How to use

1. Set SHIFTER_URL to http://[ZIMAOS-IP-ADDRESS]:7590 and install.
2. Open Shifter at that address. The setup page asks you to make the admin account.
3. Drop your files on the upload page, choose the expiry and click Upload.
4. Copy the link on the next page and share it.

## Before you install

Set `SHIFTER_URL` to `http://[ZIMAOS-IP-ADDRESS]:7590` (the address you will open Shifter at, with the port) before you install: Shifter won't start without it and only answers at that address. Then open it right away and make the admin account on the setup page; the first visitor sets it up. The image is for amd64 (x86) machines only. The app starts in under a minute.
