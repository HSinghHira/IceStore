---
site: https://martin-ueding.github.io/geo-activity-playground/
source: https://github.com/martin-ueding/geo-activity-playground
screenshots: [An activity, Heatmap, Activity overview and search]
keywords: [fitness, GPX, cycling, running, heatmap, maps, Strava, Statshunters, VeloViewer]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GAP_WORKERS
    group: General
    default: ""
    description: >-
      Web server worker processes. Empty picks from the CPU cores.
  - name: GAP_THREADS
    group: General
    default: ""
    description: >-
      Threads per worker. Empty picks a default.
---

# Geo Activity Playground

Geo Activity Playground turns your recorded outdoor activities into maps and statistics, on your own server. Upload GPX, FIT, TCX, KML or CSV files, or sync from Strava, and see every activity on a map with speed and heart rate, a heatmap of everywhere you have been, explorer tiles and squadrats, Eddington numbers, segments, a hall of fame and yearly summaries. It is like Strava, Statshunters or VeloViewer, with your data kept at home.

## Features

- Import GPX, FIT, TCX, KML and CSV files, or sync from Strava
- Activity maps coloured by speed, heart rate or elevation
- Heatmap of all your activities
- Explorer tiles and squadrats, with missing-tile planning
- Eddington number, hall of fame and summary statistics
- Segments, photos on the map, equipment and tags
- Optional upload password

## How to use

1. Open Geo Activity Playground.
2. Click Upload and add your activity files, or connect Strava in Settings.
3. Open Heatmap, Explorer or Summary to see your data.

## Before you install

There is **no sign-in by default**: anyone who can open the address can see your activities. Set an upload password in Settings to protect uploads and changes. Activity files can also be copied into `/DATA/AppData/geo-activity-playground/data/Activities` with the Files app.
