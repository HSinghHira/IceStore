---
source: https://github.com/pbogre/jetlog
keywords: [flights, flight log, travel, aviation, maps, Flighty]
screenshots: [Dashboard with world map, All flights]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: JETLOG_ADMIN_PASSWORD
    group: Sign-in
    default: "(made for you)"
    description: >-
      Password of the first user, admin. Only used on the very
      first start. Blank means one is made and printed in the
      log.
  - name: TOKEN_DURATION
    group: Sign-in
    default: "7"
    description: >-
      Days a sign-in lasts.
  - name: AUTH_HEADER
    group: Sign-in
    default: ""
    description: >-
      Header with the user name, for sign-in through a reverse
      proxy (for example Remote-User).
  - name: ENABLE_EXTERNAL_APIS
    group: Features
    default: "true"
    description: >-
      Look up flight details online. false keeps Jetlog fully
      offline.
  - name: SECRET_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that signs sign-ins. Blank means one is made and
      kept in data/icestore/secrets.env.
---

# Jetlog

Jetlog is a small, self-hosted logbook for the flights you take. Add each flight with its airports, times, seat, class and airline, and Jetlog draws your routes on a world map and adds up flights, hours, distance, airports and countries. It can import from other flight trackers, supports several users and keeps everything in one SQLite file.

## Features

- World map of your routes and visited countries
- Stats: flights, hours, distance, airports
- Airport and airline lookup built in
- Import from MyFlightradar24 and other CSV files
- Several users
- Export to CSV and iCal

## How to use

1. Open the app and sign in as admin with the password from the app log.
2. Add your flights with New Flight.
3. Change the password in Settings.

## Before you install


