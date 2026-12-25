---
site: https://librephotos.com/
source: https://github.com/LibrePhotos/librephotos
screenshots: [Photo timeline, Places map, People, Photo details]
keywords: [photos, gallery, face recognition, photo library, image search, Google Photos, Immich]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_USERNAME
    group: Admin
    default: "admin"
    description: >-
      The user name of the first admin. Only used on the first start.
  - name: ADMIN_EMAIL
    group: Admin
    default: "admin@example.com"
    description: >-
      The email of the first admin.
  - name: ALLOW_UPLOAD
    group: Library
    default: "false"
    description: >-
      Set to true to allow uploading photos from the browser.
  - name: SKIP_PATTERNS
    group: Library
    default: ""
    description: >-
      Folders or files to skip while scanning, comma separated, like @eaDir,#recycle.
  - name: MAPBOX_API_KEY
    group: Maps
    default: ""
    description: >-
      A Mapbox key
  - name: WEB_CONCURRENCY
    group: Server
    default: "2"
    description: >-
      Number of web workers. More uses more memory.
---

# LibrePhotos

LibrePhotos is a self-hosted photo manager. Point it at your photo folders and it makes thumbnails, finds and groups faces, reads places from GPS data, tags what is in each picture, and lets you search everything by people, things and places. It has albums, sharing, timelines and a map. PostgreSQL runs inside this one app.

## Features

- Timeline, albums and a world map of your photos
- Face recognition and grouping
- Search by objects, scenes, people and places
- Automatic captions and tags
- Shared albums and multiple users
- Videos and RAW files

## How to use

1. Open the app log. The CREDENTIALS box shows the admin user and password.
2. Sign in, open Settings and set your photo folder to /data (it is your Gallery folder).
3. Start a scan. Thumbnails, faces and tags appear as it works.

## Before you install

The admin user name and password are made on the first start and shown in the CREDENTIALS box in the app log. LibrePhotos downloads its AI models the first time it needs them.
