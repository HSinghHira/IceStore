---
source: https://github.com/photoview/photoview
keywords: [photos, photo gallery, gallery, albums]
screenshots: [Timeline, First setup]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PHOTOVIEW_VIDEO_HARDWARE_ACCELERATION
    group: Video
    default: ""
    description: >-
      qsv, vaapi or nvenc to use the GPU for video (needs the
      device passed in).
  - name: PHOTOVIEW_DISABLE_FACE_RECOGNITION
    group: Features
    default: ""
    description: >-
      1 turns off face recognition.
  - name: PHOTOVIEW_DISABLE_VIDEO_ENCODING
    group: Features
    default: ""
    description: >-
      1 turns off making web copies of videos.
  - name: PHOTOVIEW_DISABLE_RAW_PROCESSING
    group: Features
    default: ""
    description: >-
      1 turns off RAW photo processing.
  - name: MAPBOX_TOKEN
    group: Features
    default: ""
    description: >-
      Mapbox token to show the places map.
  - name: PHOTOVIEW_MEDIA_PROBE_TIMEOUT
    group: Advanced
    default: ""
    description: >-
      Seconds to wait when reading a media file's details.
---

# Photoview

Photoview is a fast, simple photo gallery for the pictures already on your server. Point it at a folder and it shows your albums just as they are on disk, plus a timeline, places on a map from GPS data, and people found with face recognition. Share albums or single photos with a link, give family members their own accounts, and play videos in the browser.

## Features

- Albums that follow your folders
- Timeline and map of places
- Face recognition to group people
- Share albums and photos by link, with optional password
- RAW and video support with thumbnails
- Several users, each with their own folders

## How to use

1. Open the app: the first visitor sees the setup page.
2. Make the admin user and enter /photos as the photo path.
3. Wait for the first scan, then browse your albums.

## Before you install

No default login: the first person to open the page makes the admin account, so open it right after installing and enter /photos as the photo path.
