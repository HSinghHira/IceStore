---
source: https://github.com/maptiler/tileserver-gl
keywords: [maps, map tiles, vector tiles, gis, openstreetmap, Mapbox]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: NODE_ENV
    group: Advanced
    default: "production"
    description: >-
      Keep production.
---

# TileServer GL

TileServer GL serves map tiles from MBTiles and PMTiles files, as vector tiles and as ready-drawn images, with GL styles. Use it as the map behind your own apps, Home Assistant, Leaflet or MapLibre, without a map service account. With no map files it downloads a small sample of Zurich to try.

## Features

- Vector tiles and raster images from the same data
- MapLibre GL styles, fonts and sprites
- WMTS for QGIS and other GIS apps
- Static map images of any area
- A web page to preview every map and style

## How to use

1. Download an MBTiles file, for example from MapTiler or OpenMapTiles.
2. Copy it into /DATA/AppData/tileserver-gl/data and restart the app.
3. Open TileServer GL to preview the map and copy its addresses.

## Before you install

With no map files, TileServer GL downloads a small sample map of Zurich so you can try it. Put your own .mbtiles or .pmtiles files in /DATA/AppData/tileserver-gl/data and restart.

For several maps, styles or fonts, add a config.json in the same folder (see the upstream docs).
