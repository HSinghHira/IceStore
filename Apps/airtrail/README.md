---
site: https://airtrail.johan.ohly.dk
source: https://github.com/johanohly/AirTrail
screenshots: [Flight map]
keywords: [flights, flight log, travel, map, airports, statistics, Flighty, myFlightradar24]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: MAP_PROVIDER
    group: Map
    default: "openfreemap"
    description: >-
      Where the map comes from. openfreemap needs no key; carto and protomaps need the key below.
  - name: MAP_CARTO_API_KEY
    group: Map
    default: ""
    description: >-
      Your CARTO key, when MAP_PROVIDER is carto.
  - name: MAP_PROTOMAPS_API_KEY
    group: Map
    default: ""
    description: >-
      Your Protomaps key, when MAP_PROVIDER is protomaps.
  - name: INTEGRATIONS_AERO_DATA_BOX_KEY
    group: Flight lookup
    default: ""
    description: >-
      AeroDataBox API key, to fill in flight details from a flight number.
  - name: ADDRESS_HEADER
    group: Server
    default: ""
    description: >-
      Behind a reverse proxy, the header with the visitor's address, like X-Forwarded-For.
  - name: BODY_SIZE_LIMIT
    group: Server
    default: "20M"
    description: >-
      Largest upload, including detailed flight tracks.
---

# AirTrail

AirTrail is a personal flight tracker. Log the flights you take, or import them from other apps, and see them all on a world map with statistics about distance, airports, airlines and aircraft. PostgreSQL runs inside the app.

## Features

- World map of all your flights
- Statistics for distance, time in the air, airports and airlines
- Import from MyFlightradar24, App in the Air, JetLog, TripIt and more
- Several users, each with their own flights
- Sign in with OAuth and dark mode

## How to use

1. Set ORIGIN to your ZimaOS address before you install.
2. Open AirTrail from your dashboard and create the first account.
3. Add a flight or import your history.

## Before you install

**You must set `ORIGIN` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7778`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7778`, and always open AirTrail at that address. The first account you make becomes the admin. PostgreSQL runs inside the app.
