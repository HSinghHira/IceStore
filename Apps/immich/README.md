---
site: https://immich.app
source: https://github.com/immich-app/immich
screenshots: ["Web and phone apps with timeline, map, photo details and backup"]
keywords: [photos, videos, backup, gallery, face recognition, Google Photos, iCloud Photos, PhotoPrism]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: IMMICH_LOG_LEVEL
    group: Server
    default: "log"
    description: >-
      How much Immich writes to the log. verbose, debug, log, warn or error.
  - name: IMMICH_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Addresses of reverse proxies in front of Immich, comma separated.
  - name: IMMICH_ALLOW_SETUP
    group: Server
    default: "true"
    description: >-
      Set to false to turn off the admin sign-up page.
  - name: CPU_CORES
    group: Server
    default: ""
    description: >-
      How many CPU cores the server may use. Blank finds out by itself.
  - name: DB_STORAGE_TYPE
    group: Server
    default: "SSD"
    description: >-
      HDD if the database folder is on a hard disk.
  - name: MACHINE_LEARNING_MODEL_TTL
    group: Machine learning
    default: "300"
    description: >-
      Seconds without use before a model is unloaded to free memory.
  - name: MACHINE_LEARNING_WORKERS
    group: Machine learning
    default: "1"
    description: >-
      Number of machine learning worker processes.
  - name: MACHINE_LEARNING_REQUEST_THREADS
    group: Machine learning
    default: ""
    description: >-
      Threads for machine learning requests. Blank uses the number of CPU cores.
  - name: ICESTORE_DISABLE_ML
    group: Machine learning
    default: "false"
    description: >-
      Set to true to not start the machine learning service, to save memory. Face and smart search then stop working.
---

# Immich

Immich backs up the photos and videos on your phone to your own server and shows them in a fast timeline, like Google Photos. It finds faces, places and things in your pictures, and shares albums with family. PostgreSQL, Redis and the machine learning service run inside the app.

## Features

- Automatic backup from the iPhone and Android apps
- Timeline, albums, map and memories
- Face recognition and search by what is in a photo
- Shared albums and partner sharing
- Many users, each with their own library

## How to use

1. Install the app and wait a few minutes.
2. Open Immich and make the admin account.
3. Install the Immich app on your phone and sign in with your ZimaOS address.

## Before you install

The first person to open Immich makes the admin account. PostgreSQL, Redis and the machine learning service run inside the app, so give it at least 4 GB of memory. In the phone app, use your ZimaOS address with port 7788, like `http://192.168.1.20:7788/api`.
