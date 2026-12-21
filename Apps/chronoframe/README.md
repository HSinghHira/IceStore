---
source: https://github.com/HoshinoSuzumi/chronoframe
keywords: [photos, photo gallery, gallery, maps, live photos, Google Photos]
screenshots: [Photo wall, Photo details, Map, Dashboard photo library]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NUXT_PUBLIC_APP_TITLE
    group: Site
    default: "ChronoFrame"
    description: >-
      Title of your gallery.
  - name: NUXT_PUBLIC_COLOR_MODE_PREFERENCE
    group: Site
    default: "light"
    description: >-
      light, dark or system.
  - name: NUXT_PUBLIC_MAP_PROVIDER
    group: Map
    default: "maplibre"
    description: >-
      maplibre or mapbox.
  - name: NUXT_PUBLIC_MAPBOX_ACCESS_TOKEN
    group: Map
    default: ""
    description: >-
      Mapbox token for maps in the browser.
  - name: NUXT_MAPBOX_ACCESS_TOKEN
    group: Map
    default: ""
    description: >-
      Mapbox secret token for place names.
  - name: NUXT_NOMINATIM_BASE_URL
    group: Map
    default: ""
    description: >-
      Your own Nominatim address for place names.
---

# ChronoFrame

ChronoFrame is a smooth personal photo gallery. Upload your photos and it reads their EXIF data, makes thumbnails, places them on a map and plays Apple Live Photos. Organize photos into albums, hide albums or protect them with a password, and show them off in a fast masonry wall. Photos can live on ZimaOS, in S3 or in OpenList.

## Features

- Masonry photo wall
- EXIF details and map of where photos were taken
- Apple Live Photos and HEIC
- Albums with optional passwords
- Local, S3 or OpenList storage
- Setup wizard and dashboard in the browser

## How to use

1. Open the app and follow the setup wizard to make your admin account.
2. For local storage, type /app/data/storage in the wizard.
3. Upload photos from /dashboard.

## Before you install


