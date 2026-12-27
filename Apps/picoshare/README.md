---
source: https://github.com/mtlynch/picoshare
screenshots: [The upload page, Links to share after an upload]
keywords: [file sharing, upload, share link, transfer, pastebin, WeTransfer, Pingvin Share]
variables:
  - name: PS_SHARED_SECRET
    group: Sign-in
    default: ""
    description: >-
      Your own admin passphrase. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box.
  - name: PS_BEHIND_PROXY
    group: Server
    default: "false"
    description: >-
      Set to true when PicoShare runs behind a reverse proxy, for better
      logs.
  - name: LITESTREAM_BUCKET
    group: Cloud backup (Litestream)
    default: ""
    description: >-
      An S3-compatible bucket to copy the database to, all the time. Turns
      on Litestream.
  - name: LITESTREAM_ENDPOINT
    group: Cloud backup (Litestream)
    default: ""
    description: >-
      The bucket's S3 endpoint, like https://s3.us-
      west-000.backblazeb2.com.
  - name: LITESTREAM_ACCESS_KEY_ID
    group: Cloud backup (Litestream)
    default: ""
    description: >-
      The access key ID for the bucket.
  - name: LITESTREAM_SECRET_ACCESS_KEY
    group: Cloud backup (Litestream)
    default: ""
    description: >-
      The secret access key for the bucket.
---

# PicoShare

PicoShare is a minimal file sharing app. Upload a file of any size or type, get a short link and send it to anyone; they download the file as it is, with no ads, no re-encoding and no account needed.

## Features

- Upload files of any type and size and get a direct download link
- Files are never re-encoded, so photos and videos stay full quality
- Links that expire after a time you choose, or never
- Guest links so friends can upload files to you
- Notes on each file, and download counts
- One small app with a single database file

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open PicoShare from the your dashboard, click Log in and enter that passphrase.
3. Upload a file, pick when it expires and copy its link to share.

## Before you install

Only the admin can upload, and the admin signs in with a passphrase. Every install makes its own on first start, shown in the app's logs in the box marked CREDENTIALS and saved in `/DATA/AppData/picoshare/data/.icestore-password`; to choose your own, set `PS_SHARED_SECRET` in the app settings. Files live inside the database in `/DATA/AppData/picoshare/data`, so leave room for them there. The app starts in a few seconds.
