---
site: https://github.com/keven1024/015
source: https://github.com/keven1024/015
keywords: [file sharing, text sharing, pastebin, temporary files, upload, pickup code, WeTransfer, Send]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: UPLOAD_MAXIMUM
    group: Uploads
    default: "100GiB"
    description: >-
      The most this server stores at once, like 500GiB (GiB, not GB).
  - name: SHARE_DOWNLOAD_WINDOW
    group: Uploads
    default: "12"
    description: >-
      Hours a download link stays valid once a download starts.
  - name: SITE_URL
    group: Server
    default: ""
    description: >-
      Overrides PUBLIC_URL as the start of share links.
  - name: TRUSTED_PROXY_IPS
    group: Server
    default: "127.0.0.1/32"
    description: >-
      IP ranges of a reverse proxy in front of 015, space-separated, so the real client address is used.
  - name: CLIENT_IP_HEADERS
    group: Server
    default: "X-Forwarded-For"
    description: >-
      Header with the client address that the reverse proxy sets.
---

# 015

015 shares files and text for a short time. Drop in files or paste text, choose how many downloads or how many days the share lasts, and get a link, a QR code or a short pickup code. Shares can have a password and a download notification. Large files upload in chunks and resume, files already on the server upload instantly, and images can be compressed or converted. The web app, the backend, the worker and Redis are inside this one app.

## Features

- File and text shares with a link, QR code or pickup code
- Limits by number of downloads or by days
- Password protection and download notifications
- Chunked, resumable uploads and instant upload of known files
- Image compression and format conversion
- Seven languages, works on phones

## How to use

1. Open 015 from your dashboard.
2. Drop in files (or switch to Text), click Submit, then File Share.
3. Choose the download limit and expiry, click Submit, and send the share link or pickup code.

## Before you install

015 needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7491` with your IP, because every share link starts with it. There are no accounts, so anyone who can open the page can upload; that is how 015 is meant to work. The secrets in `config.yaml` are made for your install on first start. Uploads and Redis are kept in the data folder.
