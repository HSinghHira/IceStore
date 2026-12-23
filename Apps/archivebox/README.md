---
site: https://archivebox.io
source: https://github.com/ArchiveBox/ArchiveBox
screenshots: [Saved pages, Saved page screenshot]
keywords: [web archive, bookmarks, archiving, wayback machine, pdf, screenshots, Pocket]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: BASE_URL
    group: Web
    default: ""
    description: >-
      The address people use to open ArchiveBox, like
      http://[ZIMAOS-IP-ADDRESS]:7370. The first-run steps can set it too.
  - name: SERVER_SECURITY_MODE
    group: Web
    default: "auto"
    description: >-
      How strict the web server is. The first-run steps can set it too.
  - name: PUBLIC_INDEX
    group: Access
    default: "True"
    description: >-
      Let people who are not signed in see the list of saved pages.
  - name: PUBLIC_SNAPSHOTS
    group: Access
    default: "True"
    description: >-
      Let people who are not signed in open saved pages.
  - name: ARCHIVEDOTORG_ENABLED
    group: Saving
    default: "True"
    description: >-
      Also send each link to Archive.org.
  - name: SAVE_MEDIA
    group: Saving
    default: "True"
    description: >-
      Download videos and audio.
  - name: MEDIA_MAX_SIZE
    group: Saving
    default: "750m"
    description: >-
      The largest media file to download.
  - name: TIMEOUT
    group: Saving
    default: "60"
    description: >-
      Seconds to wait for each saving method.
  - name: CHECK_SSL_VALIDITY
    group: Saving
    default: "True"
    description: >-
      False also saves pages with bad HTTPS certificates.
---

# ArchiveBox

ArchiveBox saves copies of web pages you care about. Give it links, bookmarks or a feed, and it keeps the page as HTML, PDF, a screenshot, the text, media and a WARC file, all on your own disks.

## Features

- Saves pages as HTML, PDF, screenshot, WARC and plain text
- Downloads videos and audio with yt-dlp
- Import from bookmarks, browser history, Pocket or RSS
- Search through everything you saved
- Schedules to re-save pages over time
- Everything is plain files you can open without ArchiveBox

## How to use

1. Open ArchiveBox from the your dashboard.
2. Follow the first-run steps and make the admin account.
3. Paste links on the Add page.

## Before you install

Nothing needs to be set. Open ArchiveBox right after the install: the first-run steps set it up and make the admin account. Saving big pages takes memory because it uses Chrome.
