---
source: https://github.com/Webreaper/Damselfly
keywords: [photos, photo manager, tagging, ai search, gallery, Lightroom]
screenshots: [Browsing and keywords, Photo view, AI tags]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SYNO_THUMBS
    group: Thumbnails
    default: "false"
    description: >-
      true uses Synology-style @eaDir thumbnails.
---

# Damselfly

Damselfly is a server-based photo manager for large collections. It indexes your folders quickly, lets you search by keyword, folder, date, camera or lens, and tag many photos at once with keywords that are written back into the files' EXIF data so other apps see them too. AI object and face detection suggests tags, and a basket lets you gather photos to download or export.

## Features

- Fast indexing of hundreds of thousands of photos
- Search by keyword, date, folder, camera and lens
- Bulk keyword tagging written back into the files
- AI object detection and face recognition
- Basket to collect, download or export photos
- Light and dark themes

## How to use

1. Put your photos in /DATA/Gallery.
2. Open the app and wait for the first index.
3. Search, tag and collect photos in the basket.

## Before you install

Damselfly writes keywords into your photo files. Keep a backup of /DATA/Gallery.

There is no sign-in by default; you can turn it on in Damselfly's settings.
