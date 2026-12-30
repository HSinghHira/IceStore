---
source: https://github.com/GopeedLab/gopeed
screenshots: [Task list, Desktop and phone]
keywords: [download manager, downloader, BitTorrent, magnet, HLS, IDM, Motrix, aria2]
variables:
  - name: GOPEED_USERNAME
    group: Sign-in
    default: ""
    description: >-
      User name for the web UI. Set it with GOPEED_PASSWORD to
      turn on sign-in.
  - name: GOPEED_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password for the web UI.
  - name: GOPEED_API_TOKEN
    group: API
    default: ""
    description: >-
      A token for the REST API and the browser extension.
---

# Gopeed

Gopeed is a modern, high-speed download manager. Add links over HTTP, FTP, HLS, BitTorrent files, magnet links or ed2k, and Gopeed downloads them with many connections at once. Pause and resume tasks, sort them into categories, send downloads from your browser with the extension, and add JavaScript extensions for more sites.

## Features

- Many connections per file for high speed
- HTTP, FTP, HLS, BitTorrent, magnet and ed2k
- Pause, resume, retry, categories and batch tasks
- Browser extension, REST API, webhooks and MCP for AI agents
- JavaScript extensions for more download sources
- Light and dark themes in over 20 languages

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8681 in your browser.
2. Paste a link or a magnet and press Download.
3. Find finished files in /DATA/Downloads with the Files app.

## Before you install

Gopeed has no password by default. Set GOPEED_USERNAME and GOPEED_PASSWORD in the app settings to turn on sign-in. More settings are in the Variables tab; add them in the app settings.
