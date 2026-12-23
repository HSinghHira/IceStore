---
site: https://wanderer.to
source: https://github.com/Flomp/wanderer
screenshots: [Trail details, 3D terrain map, Home]
keywords: [hiking, trails, GPX, route planner, maps, outdoor, Komoot, AllTrails, Strava]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: PUBLIC_DISABLE_SIGNUP
    group: Accounts
    default: "false"
    description: >-
      true stops new people from registering.
  - name: PUBLIC_PRIVATE_INSTANCE
    group: Accounts
    default: "false"
    description: >-
      true hides everything from people who are not signed in.
  - name: VALHALLA_URL
    group: Maps
    default: "https://valhalla1.openstreetmap.de"
    description: >-
      The Valhalla routing server for the route planner.
  - name: PUBLIC_NOMINATIM_URL
    group: Maps
    default: "https://nominatim.openstreetmap.org"
    description: >-
      The Nominatim server for place search.
  - name: BODY_SIZE_LIMIT
    group: Uploads
    default: "2G"
    description: >-
      The largest upload.
  - name: UPLOAD_USER
    group: Uploads
    default: ""
    description: >-
      A user for the auto-upload folder in
      /DATA/AppData/wanderer/data/uploads.
  - name: UPLOAD_PASSWORD
    group: Uploads
    default: ""
    description: >-
      The password of that user.
---

# wanderer

wanderer is a self-hosted trail database. Upload GPX, KML or FIT tracks, plan new routes on the map, keep a summit book with photos, and share trails and lists with friends or across the fediverse.

## Features

- Upload GPX, KML, FIT and TCX tracks
- Route planner with elevation profiles
- 2D and 3D terrain maps
- Waypoints, photos and a summit book
- Lists and sharing with other users
- Fast search and filters for all your trails
- ActivityPub: follow people on other servers
- Strava and Komoot import

## How to use

1. Set ORIGIN to http://[ZIMAOS-IP-ADDRESS]:7422 with your ZimaOS IP address.
2. Open wanderer and register an account.
3. Upload a track or plan a new trail.

## Before you install

Set ORIGIN to http://[ZIMAOS-IP-ADDRESS]:7422 with your ZimaOS IP address first; wanderer warns when it is opened at another address. wanderer, PocketBase and Meilisearch run in one container; the keys are made for each install.
