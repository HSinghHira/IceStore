---
site: https://www.opentripplanner.org/
source: https://github.com/opentripplanner/OpenTripPlanner
screenshots: [GraphQL API explorer, Walking transfer on the map, Boarding location on the map]
keywords: [trip planner, public transit, gtfs, routing, journey planner, openstreetmap, maps, Google Maps]
variables:
  - name: JAVA_OPTS
    group: Memory
    default: "-Xmx2G"
    description: >-
      Java memory settings; raise -Xmx for large areas.
---

# OpenTripPlanner

OpenTripPlanner plans journeys that combine buses, trains, trams, ferries, walking, cycling, bike share and cars, using OpenStreetMap streets and the GTFS or NeTEx timetables your transit agency publishes. Transit agencies and journey planner apps around the world run it. This app builds a graph from the files you put in its data folder and serves the APIs and a debug map you can plan trips on.

## Features

- Transit, walking, cycling, bike share and car routing
- GTFS and NeTEx timetables, GTFS-Realtime updates
- OpenStreetMap streets and elevation data
- GTFS GraphQL and Transmodel APIs
- Debug map in the browser
- Used by agencies worldwide

## How to use

1. Download an .osm.pbf extract of your area (for example from download.geofabrik.de) and your transit agency GTFS .zip.
2. Put the files in /DATA/AppData/opentripplanner/data with the Files app.
3. Wait for the graph to build (watch the app log), then open the app to plan trips on the map.
4. Delete graph.obj in that folder and restart the app to rebuild after changing files.

## Before you install

The app needs map data before it starts: put an .osm.pbf file and optional GTFS .zip files in /DATA/AppData/opentripplanner/data. Large areas need lots of memory. Raise -Xmx in JAVA_OPTS for a big city or country.
