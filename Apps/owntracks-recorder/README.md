---
source: https://github.com/owntracks/recorder
keywords: [location history, gps, tracking, location, maps, Google Timeline]
screenshots: [Live map, Track of a day]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: OTR_HOST
    group: MQTT
    default: ""
    description: >-
      MQTT broker address, if you use one (then set OTR_PORT
      to 1883).
  - name: OTR_USER
    group: MQTT
    default: ""
    description: >-
      MQTT user.
  - name: OTR_PASS
    group: MQTT
    default: ""
    description: >-
      MQTT password.
  - name: OTR_TOPIC
    group: MQTT
    default: "owntracks/#"
    description: >-
      MQTT topic to listen to.
  - name: OTR_GEOKEY
    group: Places
    default: ""
    description: >-
      OpenCage API key to turn positions into addresses.
  - name: OTR_BROWSERAPIKEY
    group: Places
    default: ""
    description: >-
      Google Maps API key for the map page.
  - name: OTR_CAFILE
    group: MQTT
    default: ""
    description: >-
      CA file in /config for TLS to the broker.
---

# OwnTracks Recorder

OwnTracks Recorder keeps the location history your phones send from the free OwnTracks app (iOS and Android) on your own server, instead of a cloud service. See where you were on a map, follow tracks day by day, look at the last position of every family member, and export the data as GeoJSON or GPX.

## Features

- Location history from the OwnTracks app on iOS and Android
- Map with last positions and day-by-day tracks
- Works over plain HTTP, no MQTT broker needed
- Several users and devices
- Export to GeoJSON, GPX and CSV
- Reverse geocoding of places (optional)

## How to use

1. Install the OwnTracks app on your phone.
2. In the app, choose HTTP mode and enter http://[ZIMAOS-IP-ADDRESS]:7206/pub as the URL, with a user and device name.
3. Open the app on ZimaOS to see your locations.

## Before you install

The map and the /pub address have no sign-in: anyone on your network can see the locations. Do not open port 7206 to the internet without a reverse proxy with a password.
