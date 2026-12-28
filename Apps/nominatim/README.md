---
site: https://nominatim.org/
source: https://github.com/osm-search/Nominatim
keywords: [geocoding, reverse geocoding, address search, openstreetmap, maps, location, Google Maps]
variables:
  - name: PBF_PATH
    group: Import
    default: ""
    description: >-
      Import a .osm.pbf file that is already inside the container instead of
      PBF_URL.
  - name: IMPORT_WIKIPEDIA
    group: Import
    default: "false"
    description: >-
      Set true to import Wikipedia importance data for better result order.
  - name: IMPORT_US_POSTCODES
    group: Import
    default: "false"
    description: >-
      Set true to import US postcodes.
  - name: IMPORT_GB_POSTCODES
    group: Import
    default: "false"
    description: >-
      Set true to import GB postcodes.
  - name: IMPORT_TIGER_ADDRESSES
    group: Import
    default: "false"
    description: >-
      Set true to import US Tiger address data.
  - name: REVERSE_ONLY
    group: Import
    default: "false"
    description: >-
      Set true when you only need reverse geocoding. The database is smaller.
  - name: FREEZE
    group: Import
    default: "false"
    description: >-
      Set true to drop the update data and save space. No updates after that.
  - name: THREADS
    group: Import
    default: ""
    description: >-
      Threads used for the import. Empty uses every CPU.
  - name: UPDATE_MODE
    group: Updates
    default: "none"
    description: >-
      continuous, once, catch-up or none.
  - name: REPLICATION_UPDATE_INTERVAL
    group: Updates
    default: "86400"
    description: >-
      How often your source publishes updates
  - name: REPLICATION_RECHECK_INTERVAL
    group: Updates
    default: "900"
    description: >-
      How long to wait before checking again
  - name: GUNICORN_WORKERS
    group: Server
    default: ""
    description: >-
      Workers that answer API requests. Empty uses every CPU.
  - name: WARMUP_ON_STARTUP
    group: Server
    default: "false"
    description: >-
      Set true to load the database into memory on start.
  - name: NOMINATIM_PASSWORD
    group: Server
    default: "qaIACxO6wMR3"
    description: >-
      Password of the internal database user. The database port is not published.
  - name: POSTGRES_SHARED_BUFFERS
    group: Database tuning
    default: "2GB"
    description: >-
      PostgreSQL shared buffers.
  - name: POSTGRES_MAINTENANCE_WORK_MEM
    group: Database tuning
    default: "10GB"
    description: >-
      PostgreSQL memory for the import.
  - name: POSTGRES_EFFECTIVE_CACHE_SIZE
    group: Database tuning
    default: "24GB"
    description: >-
      How much memory PostgreSQL can expect for caching.
---

# Nominatim

Nominatim is the search engine behind openstreetmap.org. It finds places by name or address (geocoding) and tells you the address at a point on the map (reverse geocoding), through a simple web API. This app is the mediagis build that imports the map region you choose into its own database on the first start.

## Features

- Search by name or address
- Reverse geocoding from coordinates
- JSON, GeoJSON and XML answers
- Optional daily updates from Geofabrik
- Wikipedia importance and postcode data

## How to use

1. Set PBF_URL to the extract of your region before you install.
2. Wait for the first import. Check the log; a small country takes some minutes, a big one hours.
3. Open http://[ZIMAOS-IP-ADDRESS]:8375/search?q=your+street to search.

## Before you install

Before you install, set PBF_URL to your region's .osm.pbf link from download.geofabrik.de. The default is the tiny country Monaco. The first start imports the map and can take a long time and a lot of disk space for big regions. The API answers when the import is done.
