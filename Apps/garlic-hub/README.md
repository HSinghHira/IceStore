---
site: https://garlic-signage.com
source: https://github.com/garlic-signage/garlic-hub
screenshots: [Sign-in]
keywords: [digital signage, SMIL, playlists, kiosk, screens, Xibo, media player]
variables:
  - name: APP_DEBUG
    group: Advanced
    default: "false"
    description: >-
      true shows debug output. Never on a shared server.
---

# Garlic-Hub

Garlic-Hub is a content management system for digital signage screens. Upload images, videos, PDFs and web pages to the media pool, design templates, build playlists with schedules, transitions and conditions, and send them to players such as garlic-player on Linux, Windows, Android and Raspberry Pi, or any SMIL-compatible player. It handles users and roles, versioning, approval workflows and player reports, and stores everything in SQLite in the data folder.

## Features

- Media pool for images, videos, PDFs and web pages
- Template designer and playlists with schedules
- Transitions, conditions and time-based playback
- SMIL output for garlic-player and other SMIL players
- Users, roles and an approval workflow
- Versioning and player reports

## How to use

1. Open the app and create the admin account on the first page.
2. Upload media to the media pool and build a playlist.
3. Point a player (for example garlic-player) at http://[ZIMAOS-IP-ADDRESS]:8450 and assign the playlist.

## Before you install

On the first visit Garlic-Hub asks you to create the admin account. Do this right after installing, before anyone else opens the page.
