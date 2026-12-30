---
site: https://photostructure.com
source: https://github.com/photostructure/photostructure-for-servers
screenshots: [Library by date, Folder view, Photo view, Photo details]
keywords: [photos, videos, photo library, deduplicate, Google Photos, Immich, PhotoPrism, gallery]
variables:
  - name: PS_AUTH_ADMIN_EMAIL
    group: Sign-in
    default: ""
    description: >-
      The first admin's email address for email or oidc sign-in.
  - name: PS_EMAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Outgoing mail server for sign-in codes.
  - name: PS_EMAIL_SMTP_PORT
    group: Email
    default: ""
    description: >-
      Mail server port.
  - name: PS_EMAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail user name.
  - name: PS_EMAIL_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Mail password.
  - name: PS_EMAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address for sign-in codes.
  - name: PS_LOG_LEVEL
    group: Logging
    default: ""
    description: >-
      error or warn or info or debug.
---

# PhotoStructure

PhotoStructure gathers the photos and videos from all your folders, drives and phones into one library sorted by date. It finds and merges duplicates, reads camera and lens details, and lets you browse by when, where, camera, keyword and folder. Your originals stay where they are, and the library is plain folders you can read without PhotoStructure.

## Features

- One library from many folders and drives, sorted by date
- Finds and merges duplicate photos and videos
- Browse by date, camera, lens, keyword and folder
- RAW, HEIC and video support with fast previews
- Library kept as plain folders and files
- Sign-in by emailed codes or OpenID Connect

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8623 in your browser.
2. Follow the welcome steps and add your photo folders.
3. Wait while PhotoStructure imports and makes previews.
4. Browse your library by date, camera or folder.

## Before you install

Sign-in is off with PS_AUTH_MODE set to none. To make people sign in, set PS_AUTH_MODE to email with PS_AUTH_ADMIN_EMAIL and your mail server, or to oidc. Your /DATA/Gallery folder appears as /media/Gallery. Pick it in the welcome steps to import it. More settings are in the Variables tab; add them in the app settings.
