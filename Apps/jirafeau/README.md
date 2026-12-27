---
site: https://gitlab.com/jirafeau/Jirafeau
source: https://gitlab.com/jirafeau/Jirafeau
keywords: [jirafeau, file sharing, upload, share link, transfer, wetransfer]
variables:
  - name: UPLOAD_PASSWORD
    group: Access
    default: ""
    description: >-
      A password needed to upload, so only you can add files.
  - name: ENABLE_CRYPT
    group: Files
    default: "false"
    description: >-
      Set to true to encrypt files on disk.
---

# Jirafeau

Jirafeau is a simple file sharing site. Upload a file of any size and get a download link, with an expiry time, a password or one-time download if you want, and a link to delete it.

## Features

- Upload files of any size
- Expiry, password and one-time links
- Delete links
- Optional encryption
- No database

## How to use

1. Set ADMIN_PASSWORD in the app settings.
2. Open http://[ZIMAOS-IP-ADDRESS]:8310.
3. Upload a file and share its link.

## Before you install

Set ADMIN_PASSWORD in the app settings before you use it. Open http://[ZIMAOS-IP-ADDRESS]:8310 after installing.
