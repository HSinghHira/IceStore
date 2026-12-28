---
site: https://github.com/deadlocker8/SportTracker
source: https://github.com/deadlocker8/SportTracker
screenshots: [Workouts, Map of all workouts, Distance per month chart, Month goals]
keywords: [sport tracker, workouts, GPX, cycling, running, fitness, Strava, statistics]
variables:
  - name: SECRET_KEY
    group: Security
    default: ""
    description: >-
      Key that signs sessions. Blank uses the one made on the first start.
  - name: TILE_HUNTING_WARM_CACHES
    group: Tile hunting
    default: "true"
    description: >-
      Build the tile hunting caches when the app starts (true or false).
  - name: GPX_PREVIEW_ENABLED
    group: GPX previews
    default: "false"
    description: >-
      Make preview pictures of GPX tracks with a separate GpxToImageRenderer
      server (true or false).
  - name: GPX_PREVIEW_URL
    group: GPX previews
    default: "http://localhost:3000"
    description: >-
      Address of the GpxToImageRenderer server.
---

# SportTracker

SportTracker keeps your sport activities on your own server. Log distance workouts like cycling, running and hiking with GPX tracks, and fitness workouts with sets and exercises. See everything on maps and charts, set monthly and yearly goals, follow your equipment, plan tours, and hunt map tiles. Several people can use one server, each with their own account and data.

## Features

- Distance and fitness workouts with GPX tracks
- Maps of single and all workouts, heatmaps
- Monthly and yearly goals and achievements
- Charts and annual statistics
- Planned tours and long distance tours
- Tile hunting map and share codes
- Equipment and maintenance tracking
- Several users, each with their own data

## How to use

1. Open SportTracker and sign in as admin with the password from admin-password.txt in the data folder.
2. Change the admin password in the settings, and add accounts for other people.
3. Add a workout, upload a GPX track and look at it on the map.

## Before you install

Sign in as admin. The password is made on the first start and saved in /DATA/AppData/sporttracker/data/admin-password.txt (open it with the Files app).
