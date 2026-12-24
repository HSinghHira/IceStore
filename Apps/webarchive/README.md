---
site: https://github.com/derfenix/webarchive
source: https://github.com/derfenix/webarchive
keywords: [web archive, bookmarks, save pages, PDF, read later, ArchiveBox, SingleFile, Wayback Machine]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: LOGGING_DEBUG
    group: General
    default: "false"
    description: >-
      true writes debug logs.
  - name: UI_ENABLED
    group: General
    default: "true"
    description: >-
      false turns the web page off and leaves only the API.
  - name: UI_PREFIX
    group: General
    default: "/"
    description: >-
      Path of the web page.
  - name: PDF_LANDSCAPE
    group: PDF
    default: "false"
    description: >-
      Landscape pages.
  - name: PDF_GRAYSCALE
    group: PDF
    default: "false"
    description: >-
      Grey PDF.
  - name: PDF_MEDIA_PRINT
    group: PDF
    default: "true"
    description: >-
      Use the page's print style.
  - name: PDF_ZOOM
    group: PDF
    default: "1.0"
    description: >-
      Zoom.
  - name: PDF_VIEWPORT
    group: PDF
    default: "1280x720"
    description: >-
      Browser window size.
  - name: PDF_DPI
    group: PDF
    default: "150"
    description: >-
      PDF resolution.
  - name: PDF_FILENAME
    group: PDF
    default: "page.pdf"
    description: >-
      PDF file name.
---

# Webarchive

Webarchive keeps your own copies of web pages. Paste an address and it saves the page as a single HTML file with its pictures, styles and scripts inside, as a PDF, and with the server's response headers, so you can read it later even if the page changes or disappears. It has a simple web page and an API, and keeps everything in one folder.

## Features

- Save pages as one self-contained HTML file
- Save pages as PDF, with page size, zoom and DPI settings
- Keep the response headers
- Simple web page to add and open pages
- REST API for scripts and bookmarklets
- One folder, no database server

## How to use

1. Open Webarchive.
2. Paste a web address and pick the formats.
3. Open the saved page from the list.

## Before you install

There is **no sign-in**: anyone who can open the address can add and read saved pages. Keep it on your home network, or put it behind a reverse proxy with a password.
