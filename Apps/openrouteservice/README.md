---
site: https://openrouteservice.org/
source: https://github.com/GIScience/openrouteservice
screenshots: [Isochrones]
keywords: [routing, directions, isochrones, distance matrix, openstreetmap, navigation, Google Maps API]
variables:
  - name: XMS
    group: Memory
    default: "1g"
    description: >-
      Memory Java starts with.
  - name: ors.engine.profiles.driving-car.enabled
    group: Profiles
    default: "true"
    description: >-
      Car routing.
  - name: ors.engine.profiles.driving-hgv.enabled
    group: Profiles
    default: "false"
    description: >-
      Truck routing.
  - name: ors.engine.profiles.cycling-regular.enabled
    group: Profiles
    default: "false"
    description: >-
      Bike routing.
  - name: ors.engine.profiles.foot-walking.enabled
    group: Profiles
    default: "false"
    description: >-
      Walking routes.
  - name: ors.engine.profiles.wheelchair.enabled
    group: Profiles
    default: "false"
    description: >-
      Wheelchair routes.
  - name: ors.engine.elevation.preprocessed
    group: Elevation
    default: "false"
    description: >-
      Use preprocessed elevation data.
  - name: CONTAINER_LOG_LEVEL
    group: Logs
    default: "INFO"
    description: >-
      DEBUG, INFO, WARN or ERROR.
---

# openrouteservice

openrouteservice is the routing engine from HeiGIT at Heidelberg University. It answers directions, isochrones (how far you get in a given time), time and distance matrices, snapping and elevation questions on OpenStreetMap data, for cars, trucks, bikes, wheelchairs and walking, through a web API. It starts with a small test map of Heidelberg; add your own region's map file.

## Features

- Directions for car, truck, bike, foot and wheelchair
- Isochrones and reachability
- Time and distance matrices
- Snapping and elevation
- Swagger API docs

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8376/ors/v2/health and wait for ready.
2. Copy your region's .osm.pbf into the files folder of the app's data folder with the Files app.
3. Set ors.engine.profile_default.build.source_file to that file and REBUILD_GRAPHS to True, then restart.
4. Ask for routes at /ors/v2/directions/driving-car.

## Before you install

The app starts with a small test map of Heidelberg in Germany. To route in your area, add your own .osm.pbf map file from download.geofabrik.de. Building graphs for a big region takes a long time and a lot of memory.
