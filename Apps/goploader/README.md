---
site: https://depado.github.io/goploader/
source: https://github.com/depado/goploader
keywords: [file sharing, pastebin, upload, share links, encrypted, curl, transfer, WeTransfer, Pastebin]
services:
  - { name: Goploader, path: /, icon: globe }
variables:
  - name: GOPLOADER_TOKEN
    group: Uploads
    default: ""
    description: >-
      A secret word people must send to upload. Leave it out so anyone who
      can open the page can upload.
  - name: GOPLOADER_SIZE_LIMIT
    group: Uploads
    default: "20"
    description: >-
      Largest file people can upload, in MB.
  - name: GOPLOADER_DISK_QUOTA
    group: Uploads
    default: "0"
    description: >-
      Most space all uploads together may use, in GB. 0 means no limit.
  - name: GOPLOADER_VIEW_LIMIT
    group: Uploads
    default: "5"
    description: >-
      Highest download limit people can pick for a link.
  - name: GOPLOADER_UNIURI_LENGTH
    group: Uploads
    default: "10"
    description: >-
      Length of the random name in each link.
  - name: GOPLOADER_DISABLE_ENCRYPTION
    group: Uploads
    default: "false"
    description: >-
      Set to true to store files without encryption.
  - name: GOPLOADER_ALWAYS_DOWNLOAD
    group: Web page
    default: "false"
    description: >-
      Set to true so links always download the file instead of showing it in
      the browser.
  - name: GOPLOADER_SENSITIVE_MODE
    group: Web page
    default: "false"
    description: >-
      Set to true so the web page shows only the upload form and no other
      information.
  - name: GOPLOADER_STATS
    group: Web page
    default: "true"
    description: >-
      Set to false to hide the upload statistics on the web page.
  - name: GOPLOADER_FULLDOC
    group: Web page
    default: "false"
    description: >-
      Set to true to show the full documentation on the web page.
  - name: GOPLOADER_LOGLEVEL
    group: Logs
    default: "info"
    description: >-
      How much the log says: debug, info, error or disabled.
---

# Goploader

Goploader is a small file-sharing server. Upload a file or paste text and get a short link back. Every file is encrypted on the server with its own key, and the key only lives in the link, so the server can't read files on its own.

## Features

- Upload from the web page, with curl or with the goploader command-line client
- Each file is encrypted with its own key, which is only in the link
- Links that expire after a time or after a number of downloads
- Size limit and total disk quota
- Optional upload token, so only people you trust can upload

## How to use

1. Open Goploader from your dashboard.
2. Pick a file, choose how long it stays and upload it.
3. Copy the link and send it.
4. From a terminal, upload with: `curl -F file=@photo.jpg http://[ZIMAOS-IP-ADDRESS]:7467/`

## Before you install

Set `PUBLIC_URL` to the address you open Goploader on, like `http://192.168.1.20:7467` with your ZimaOS IP (or your domain behind a reverse proxy). The links Goploader hands out start with it, so with `localhost` they only work on the server itself. It starts in a few seconds and needs no setup page: the IceStore image writes Goploader's `conf.yml` from the app settings on every start.

Anyone who can open the page can upload. Add `GOPLOADER_TOKEN` to require a secret word. The size limit, disk quota and the other settings are in the Variables tab; add them in the app settings and restart the app.
