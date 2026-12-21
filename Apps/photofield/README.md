---
source: https://github.com/SmilyOrg/photofield
keywords: [photos, photo viewer, gallery, photo library]
screenshots: [Album timeline and wall layouts, Search by text, Photo menu]
services:
  - { name: Web App, path: /, icon: globe }
---

# Photofield

Photofield is a photo viewer that shows your whole collection as one zoomable map. Zoom out to see years of pictures at once, zoom in to a single photo, like a map app. It only reads your files and never changes them.

## Features

- One zoomable view of tens of thousands of photos
- Timeline, album and wall layouts
- Fast indexing of folders, with dates, colours and places from EXIF
- Optional AI search by text when an AI server is set up
- Videos are shown too
- Read-only, your files are never touched

## How to use

1. Put your photos in /DATA/Gallery on ZimaOS.
2. Open Photofield from the ZimaOS dashboard and open the photos collection.
3. Wait for the first index, then scroll and zoom.

## Before you install

- **Your photos:** `/DATA/Gallery` on ZimaOS is the `photos` collection. Photofield only reads it.
- **There is no login.** Anyone who can open the page sees your photos. Keep it on your home network.
- More collections, layouts and AI search are set in `data/configuration.yaml`.
- The first index of a big folder takes a while; later visits are fast.

Photofield is at http://[ZIMAOS-IP-ADDRESS]:7132.
