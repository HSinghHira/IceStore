---
site: https://stumpapp.dev
source: https://github.com/stumpapp/stump
keywords: [comics, manga, ebooks, reader, media server, Komga]
screenshots: [Series dark, Series light, Smart list filters]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: OPDS feed, path: /opds/v1.2/catalog, icon: package }
variables:
  - name: STUMP_SESSION_TTL
    group: Sign-in
    default: "259200"
    description: >-
      How long you stay signed in, in seconds. The default is 3 days.
  - name: STUMP_ALLOWED_ORIGINS
    group: Address
    default: ""
    description: >-
      Other addresses allowed to call the API, comma separated, like
      https://books.example.com.
  - name: STUMP_TRUST_PROXY_HEADERS
    group: Address
    default: "false"
    description: >-
      Set true behind a reverse proxy, so Stump sees visitors' real
      addresses.
  - name: STUMP_OIDC_ENABLED
    group: OIDC
    default: "false"
    description: >-
      Set true to sign in with an OIDC provider like Authentik.
  - name: STUMP_OIDC_ISSUER_URL
    group: OIDC
    default: ""
    description: >-
      Your provider's issuer address.
  - name: STUMP_OIDC_CLIENT_ID
    group: OIDC
    default: ""
    description: >-
      The client id from your provider.
  - name: STUMP_OIDC_CLIENT_SECRET
    group: OIDC
    default: ""
    description: >-
      The client secret from your provider.
  - name: STUMP_OIDC_ALLOW_REGISTRATION
    group: OIDC
    default: ""
    description: >-
      Make a Stump user the first time someone signs in with OIDC.
  - name: STUMP_OIDC_DISABLE_LOCAL_AUTH
    group: OIDC
    default: "false"
    description: >-
      Set true to turn off Stump passwords and only allow OIDC.
  - name: STUMP_ENABLE_KOBO_SYNC
    group: Sync
    default: ""
    description: >-
      Set true to sync reading progress with Kobo readers.
  - name: STUMP_ENABLE_KOREADER_SYNC
    group: Sync
    default: ""
    description: >-
      Set true to sync reading progress with KOReader.
  - name: STUMP_ENABLE_UPLOAD
    group: Files
    default: ""
    description: >-
      Set true to allow uploading books from the browser.
  - name: STUMP_MAX_FILE_UPLOAD_SIZE
    group: Files
    default: ""
    description: >-
      Biggest book upload, in bytes.
  - name: STUMP_PDF_RENDER_DPI
    group: PDF
    default: ""
    description: >-
      Sharpness of PDF pages. Higher looks better but is slower.
  - name: STUMP_VERBOSITY
    group: Logs
    default: ""
    description: >-
      How much to log, from 0 (quiet) to 3 (everything).
---

# Stump

Stump is a server for your comics, manga and ebooks. Point it at your folders and read in the browser, or in any reading app that speaks OPDS. It is still beta software.

## Features

- Readers for EPUB, PDF, CBZ and CBR in the browser
- OPDS 1.2 and 2.0 feeds for reading apps
- Notes and highlights in EPUB books
- Users with rights and age limits, and OIDC sign-in
- Kobo and KOReader reading sync, and themes

## How to use

1. Open Stump right away and make the first account. It becomes the server owner.
2. Make a library and pick a folder under /DATA, like /DATA/Media/Books.
3. Stump scans it; start reading.

## Before you install

Stump has no default login: the first account made at http://[ZIMAOS-IP-ADDRESS]:7020 becomes the server owner, so make yours right after installing. Your ZimaOS storage is shared at /DATA, so a library can be any folder there (Kavita and Kapowarr in IceStore can use the same folders). Reading apps connect to the OPDS feed at http://[ZIMAOS-IP-ADDRESS]:7020/opds/v1.2/catalog with your Stump login. Stump is beta software: back up the config folder before updates.
