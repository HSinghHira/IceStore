---
site: https://samr1.github.io/FitTrackee/
source: https://github.com/SamR1/FitTrackee
screenshots: [Statistics, Map of workouts, Dashboard, Workout photo]
keywords: [fitness, workouts, gpx, running, cycling, hiking, Strava, tracker]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: First start
    default: "admin@example.com"
    description: >-
      The email of the first admin. Only used on the very first start.
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
  - name: EMAIL_URL
    group: Email
    default: ""
    description: >-
      Your mail server, like
      smtp://user:pass@mail.example.com:587?tls=True. Empty turns email
      off.
  - name: SENDER_EMAIL
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: TILE_SERVER_URL
    group: Maps
    default: ""
    description: >-
      Your own map tile server.
  - name: MAP_ATTRIBUTION
    group: Maps
    default: ""
    description: >-
      The credit line shown on maps from your tile server.
  - name: STADIAMAPS_API_KEY
    group: Maps
    default: ""
    description: >-
      A Stadia Maps key for its map styles.
  - name: THUNDERFOREST_API_KEY
    group: Maps
    default: ""
    description: >-
      A Thunderforest key for its map styles.
  - name: WEATHER_API_PROVIDER
    group: Weather
    default: ""
    description: >-
      visualcrossing to add the weather to workouts.
  - name: WEATHER_API_KEY
    group: Weather
    default: ""
    description: >-
      The weather service key.
  - name: ENABLE_HEATMAP
    group: Features
    default: "False"
    description: >-
      True shows the heatmap. Run ftcli workouts rebuild_heatmap first.
  - name: JWT_SESSION_DURATION
    group: Security
    default: "60"
    description: >-
      Minutes a sign-in lasts.
  - name: JWT_COOKIE_SECURE
    group: Security
    default: ""
    description: >-
      true marks sign-in cookies Secure. Empty: on when UI_URL starts with
      https.
  - name: APP_WORKERS
    group: Performance
    default: "1"
    description: >-
      How many web workers run.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warning or error.
---

# FitTrackee

FitTrackee is a self-hosted tracker for outdoor activities. Upload GPX, FIT, KML or TCX files from your watch or phone, and see each workout on a map with charts, records and statistics.

## Features

- Upload GPX, FIT, KML and TCX files
- Maps, elevation and speed charts for every workout
- Statistics and personal records by sport
- Equipment tracking
- Follow other users, comments and likes
- Works on phones, with OAuth apps

## How to use

1. Open the FitTrackee log in the ZimaOS app settings and copy the admin email and password.
2. Open FitTrackee and log in.
3. Click Add a workout and upload a GPX file.

## Before you install

Replace `[ZIMAOS-IP-ADDRESS]` in `UI_URL` with your ZimaOS IP address before you install. This is an all-in-one build: FitTrackee and PostgreSQL with PostGIS run in one container. On first start it makes the admin account and shows the login in the log.
