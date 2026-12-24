---
site: https://docs.endurain.com
source: https://github.com/endurain-project/endurain
screenshots: [Home page with activities and goals, Activity page with stats and map, Gear page]
keywords: [fitness, running, cycling, workouts, gpx, strava, garmin, activity tracker]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: BEHIND_PROXY
    group: Network
    default: ""
    description: >-
      Set to true when Endurain runs behind a reverse proxy. Needs
      TRUSTED_PROXIES.
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      IPs or ranges of your reverse proxy, separated by commas.
---

# Endurain

Endurain is a self-hosted fitness tracker. Upload activities from GPX, TCX and FIT files or sync them from Strava and Garmin Connect, then see maps, laps, heart rate and power, gear use and your progress over time. PostgreSQL runs inside the app.

## Features

- Import GPX, TCX and FIT files, or sync Strava and Garmin Connect
- Maps, splits, heart rate, power and pace charts
- Gear tracking with distance per shoe or bike
- Health data such as weight and steps
- Several users, followers and privacy settings

## How to use

1. Open Endurain from the your dashboard.
2. Enter the setup token from the app's log, then create the first administrator.
3. Upload an activity file or connect Strava or Garmin Connect in Settings.

## Before you install

`ENDURAIN_HOST` must be the address you open Endurain at, like `http://192.168.1.20:7754`, or sign in fails. The first page asks for a setup token that Endurain prints in the app's log on every start. The secret keys are made on the first start and kept in the app's data folder with the database and your activity files. Strava sync needs HTTPS.
