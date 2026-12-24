---
source: https://github.com/jovandeginste/workout-tracker
screenshots: [Dashboard, Workout, Heatmap]
keywords: [fitness, workouts, running, cycling, GPX, heatmap, sports tracker, Strava, Garmin Connect]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: WT_REGISTRATION_DISABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so new people cannot make an account themselves.
  - name: WT_LOCAL_LOGIN_DISABLED
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true to turn off password sign-in when every user signs in with LDAP or OpenID Connect.
  - name: WT_LOGIN_CUSTOM_TEXT
    group: Sign-up and accounts
    default: ""
    description: >-
      A message in Markdown shown on the sign-in page.
  - name: WT_SOCIALS_DISABLED
    group: Features
    default: "false"
    description: >-
      Set to true to hide the share-on-social-media buttons.
  - name: WT_OFFLINE
    group: Features
    default: "false"
    description: >-
      Set to true to stop looking up place names online (no outside requests).
  - name: WT_AUTO_IMPORT_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to import workout files that users drop in their auto-import folder.
  - name: WT_SWAGGER_ENABLED
    group: Features
    default: "false"
    description: >-
      Set to true to serve the API documentation at /swagger/.
  - name: WT_JWT_ENCRYPTION_KEY
    group: Server
    default: ""
    description: >-
      The key that signs sign-in sessions. It is made on the first start and kept in /data/.jwt_encryption_key; only set it to use your own.
  - name: WT_WORKER_DELAY_SECONDS
    group: Server
    default: "60"
    description: >-
      Seconds between background runs that process new workouts.
  - name: WT_DEBUG
    group: Logs
    default: "false"
    description: >-
      Set to true for detailed logs.
---

# Workout Tracker

Workout Tracker keeps your workouts on your own server. Upload GPX, TCX or FIT files (by hand or from apps like FitoTrack), add manual workouts like weight lifting or swimming, track daily stats such as weight and steps, and see your progress in statistics, records, route segments and a heatmap of everywhere you have been. It works for you, your family and friends, each with their own account.

## Features

- Upload GPX, TCX and FIT files, by hand or through the API
- Manual workouts with repetitions, weight or duration
- Daily measurements (weight, steps and more)
- Route segments that are matched to your workouts
- Statistics, records, equipment and a heatmap
- Several users, LDAP or OpenID Connect sign-in

## How to use

1. Open Workout Tracker from your dashboard.
2. Sign in as `admin` with password `admin`, then change the password under Profile.
3. Click Add workout and upload a GPX, TCX or FIT file.

## Before you install

Nothing needs to be set. On the first start Workout Tracker makes an `admin` account with the password `admin` (also shown in the app's logs, in the box marked CREDENTIALS): sign in at `http://[ZIMAOS-IP-ADDRESS]:7603` and change it right away. This install's sign-in key is made on the first start and kept in the data folder, so you stay signed in after updates. Anyone can make an account on the sign-in page until you set `WT_REGISTRATION_DISABLED=true`. More settings are in the Variables tab; add them in the app settings.
