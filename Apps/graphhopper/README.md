---
site: https://www.graphhopper.com/
source: https://github.com/graphhopper/graphhopper
screenshots: [Route planning, Public transit, Isochrone]
keywords: [routing, route planner, directions, openstreetmap, maps, navigation, Google Maps]
variables:
  - name: GRAPH
    group: Data
    default: "/data/default-gh"
    description: >-
      Folder of the built routing graph.
---

# GraphHopper

GraphHopper plans routes on OpenStreetMap data for cars, bikes and walking. It comes with a map page where you click start and end points and get the route with turn-by-turn directions, plus an API for your own apps, isochrones and map matching. This app downloads the map region you choose and builds the routing graph on the first start.

## Features

- Car, bike and foot routing
- Map page with turn-by-turn directions
- Routing, isochrone and map matching APIs
- Elevation and route details
- Any region from OpenStreetMap

## How to use

1. Set URL to the .osm.pbf extract for your region.
2. Wait for the first import. A small country takes a few minutes.
3. Open http://[ZIMAOS-IP-ADDRESS]:8374/maps/ and click two points on the map.

## Before you install

Before you install, set URL to the map extract of your region from download.geofabrik.de. The default is the tiny country Andorra. Big regions need a lot of memory and time to build. Raise JAVA_OPTS and the memory limit for a whole country.
