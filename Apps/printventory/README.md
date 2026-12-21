---
source: https://github.com/TechJeeper/Printventory
keywords: [3d printing, 3d models, stl, file organizer, tags]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: STL_HOME_EXCLUDE
    group: Library
    default: ""
    description: >-
      Folders inside the library to skip when scanning,
      separated by commas (like /mnt/models/cache).
  - name: PRINTVENTORY_ENV_OVERRIDES_SETTINGS
    group: Library
    default: ""
    description: >-
      1 makes STL_HOME, STL_HOME_EXCLUDE and PRINTVENTORY_PORT
      win over what is saved in Settings, on every start.
  - name: PRINTVENTORY_PREVIEW_3MF_WORKER_MEMORY_MB
    group: Performance
    default: "512"
    description: >-
      Memory for reading a 3MF file for preview, in MB.
  - name: PRINTVENTORY_PREVIEW_3MF_MAX_FILE_SIZE_MB
    group: Performance
    default: "200"
    description: >-
      Biggest 3MF file Printventory previews, in MB.
  - name: PRINTVENTORY_MAX_OLD_SPACE_MB
    group: Performance
    default: ""
    description: >-
      Memory limit for the app's JavaScript engine, in MB.
      Empty sizes it from the container limit.
  - name: PRINTVENTORY_GPU
    group: Performance
    default: "auto"
    description: >-
      GPU for making thumbnails: auto, nvidia or swiftshader
      (software).
  - name: PRINTVENTORY_TLS_CERT
    group: HTTPS
    default: ""
    description: >-
      Path to a certificate file inside the app, to serve
      https itself. You can also set this up under Settings,
      HTTPS / SSL.
  - name: PRINTVENTORY_TLS_KEY
    group: HTTPS
    default: ""
    description: >-
      Path to the certificate's key file inside the app.
---

# Printventory

Printventory keeps your 3D printing library in order. It scans your folders of STL, 3MF, OBJ, STEP and G-code files, makes a thumbnail of every model, finds duplicates, and lets you tag, rate, search and group them into collections. It can also track printers, filament and a print queue, and open files in your slicer.

## Features

- Scans folders and makes a thumbnail for every model
- Tags, ratings, notes, collections and saved searches
- Finds duplicate files, even when renamed
- 3D preview in the browser
- Printers, filament spools (Spoolman) and a print queue
- Optional AI tagging and an MCP server

## How to use

1. Put your model files in the models folder (or point that folder at your library before you install).
2. Open the app and run a scan from the sidebar.
3. Tag, search and group your models.

## Before you install

Change the models folder to where your 3D files are before you install. Printventory has no sign-in: anyone on your network can open it, so don't publish the port to the internet.

Making thumbnails needs memory; the app is allowed up to 4 GB. It runs on amd64 (Intel and AMD) machines only.
