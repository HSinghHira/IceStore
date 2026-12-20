---
source: https://github.com/dutchcoders/transfer.sh
keywords: [file sharing, cli, uploads, file transfer]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: HTTP_AUTH_USER
    group: Access
    default: ""
    description: >-
      User name needed to upload. Not set: anyone on your
      network can upload.
  - name: HTTP_AUTH_PASS
    group: Access
    default: ""
    description: >-
      Password needed to upload, with HTTP_AUTH_USER.
  - name: PURGE_DAYS
    group: Housekeeping
    default: ""
    description: >-
      Days before uploads are deleted. Not set: files are
      kept.
  - name: MAX_UPLOAD_SIZE
    group: Limits
    default: ""
    description: >-
      Largest upload in kilobytes. Empty means no limit.
  - name: RATE_LIMIT
    group: Limits
    default: ""
    description: >-
      Requests per minute per address.
  - name: RANDOM_TOKEN_LENGTH
    group: Links
    default: "10"
    description: >-
      Length of the random part of each link.
  - name: IP_WHITELIST
    group: Access
    default: ""
    description: >-
      Only these addresses may use the server (comma
      separated).
  - name: IP_BLACKLIST
    group: Access
    default: ""
    description: >-
      These addresses may not use the server.
  - name: HTTP_AUTH_IP_WHITELIST
    group: Access
    default: ""
    description: >-
      Addresses that may upload without the password.
  - name: CORS_DOMAINS
    group: Access
    default: ""
    description: >-
      Domains allowed to call the API from a browser.
  - name: PURGE_INTERVAL
    group: Housekeeping
    default: ""
    description: >-
      Hours between purge runs.
  - name: EMAIL_CONTACT
    group: General
    default: ""
    description: >-
      Contact email shown on the page.
  - name: CLAMAV_HOST
    group: Scanning
    default: ""
    description: >-
      ClamAV server to scan uploads.
  - name: VIRUSTOTAL_KEY
    group: Scanning
    default: ""
    description: >-
      VirusTotal API key to scan uploads.
---

# transfer.sh

transfer.sh shares files with a simple link. Upload from the browser, or from a terminal with one curl command, and get back a link to send to anyone on your network. Links can be limited to a number of downloads or days, files can be deleted with their delete link, and old files are purged on their own.

## Features

- Upload with curl, wget or the browser
- Link limits: most downloads and most days
- Delete links for every upload
- Automatic purge of old files
- Optional password for uploads
- Inline previews for images, video and text

## How to use

1. Open the app and drop a file on the page, or run curl --upload-file ./file.txt http://[ZIMAOS-IP-ADDRESS]:7204/file.txt
2. Share the link you get back.

## Before you install

Anyone on your network can upload unless you set HTTP_AUTH_USER and HTTP_AUTH_PASS. Downloads only need the link.
