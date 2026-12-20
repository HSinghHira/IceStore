---
source: https://github.com/gbbirkisson/spis
keywords: [photos, video gallery, photo gallery, gallery, pictures]
screenshots: [Gallery]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SPIS_PROCESSING_SCHEDULE
    group: Scanning
    default: "0 0 2 * * *"
    description: >-
      When to look for new pictures, as a cron line with seconds
      (2 AM by default).
  - name: SPIS_FEATURE_FAVORITE
    group: Features
    default: "true"
    description: >-
      false hides favourites.
  - name: SPIS_FEATURE_ARCHIVE
    group: Features
    default: "true"
    description: >-
      false hides the archive button.
  - name: SPIS_FEATURE_DELETE_ON_ARCHIVE
    group: Features
    default: "false"
    description: >-
      true deletes a picture when you archive it. Careful.
  - name: SPIS_FEATURE_FOLLOW_SYMLINKS
    group: Features
    default: "true"
    description: >-
      false ignores linked folders.
  - name: SPIS_SLIDESHOW_DURATION_SECONDS
    group: Features
    default: "5"
    description: >-
      Seconds each picture shows in a slideshow.
  - name: RUST_LOG
    group: Logs
    default: "error,spis=info"
    description: >-
      How much is logged.
---

# spis

spis (Simple Private Image Server) shows a folder of photos and videos as a fast, endless gallery. There is no database to set up: point it at your pictures and it makes thumbnails and sorts them by date. It runs well even on a Raspberry Pi with tens of thousands of images.

## Features

- Endless scrolling gallery, sorted by the date the photo was taken
- Filter by year, month, favourites and sub-folders
- Favourites and an archive for pictures you want to hide
- Slideshows, and multi-select with a long press
- New files show up by themselves
- Works well on phones and installs as an app

## How to use

1. Put your photos in /DATA/Gallery on ZimaOS.
2. Open spis from the ZimaOS dashboard and wait for the first scan.
3. Scroll, filter by year and mark favourites.

## Before you install

- **Your pictures:** spis shows `/DATA/Gallery` on ZimaOS. The first scan runs on start and makes thumbnails; a big folder takes a while.
- **There is no login.** Anyone who can open the page sees your pictures. Keep it on your home network, or put a reverse proxy with a login in front.
- Archiving a picture moves it to an archive folder; it is never deleted unless you turn on `SPIS_FEATURE_DELETE_ON_ARCHIVE`.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

spis is at http://[ZIMAOS-IP-ADDRESS]:7131.
