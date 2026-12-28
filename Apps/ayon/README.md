---
site: https://ayon.ynput.io
source: https://github.com/ynput/ayon-docker
keywords: [VFX pipeline, animation, production tracking, game studio, ShotGrid, Ftrack, review, assets]
variables:
  - name: AYON_SERVER_WORKERS
    group: Performance
    default: "1"
    description: >-
      Number of server worker processes.
  - name: AYON_SERVER_LOG_LEVEL
    group: Logging
    default: "warning"
    description: >-
      Server log level (debug, info, warning, error).
  - name: AYON_AUTH_PASS_MIN_LENGTH
    group: Security
    default: "8"
    description: >-
      Shortest password users may set.
  - name: AYON_AUTH_PASS_COMPLEX
    group: Security
    default: "true"
    description: >-
      true makes users pick passwords with letters, numbers and symbols.
---

# AYON

AYON is the open pipeline platform for studios. It tracks projects, shots, assets and tasks, versions and reviews, and connects artists' tools such as Maya, Houdini, Nuke, Blender, Unreal and Photoshop through the AYON launcher and addons. Producers plan work, artists publish and load files with the right versions, and supervisors review media with comments and annotations. This app runs the AYON server with its PostgreSQL and Redis inside one container.

## Features

- Projects, folders, tasks, products and versions
- Review with comments and annotations
- Addons for DCC tools like Maya, Houdini, Nuke and Blender
- Bundles to control which addon versions artists use
- Users, access groups and project roles
- REST and GraphQL APIs plus webhooks and services

## How to use

1. Open the app and create the first administrator account.
2. Install the addons and create a production bundle from the Market and Bundles pages.
3. Install the AYON launcher on artists' computers and point it at http://[ZIMAOS-IP-ADDRESS]:8461.

## Before you install

Create the administrator account right after installing. The first person to open the app gets it. Artists connect with the AYON launcher at http://[ZIMAOS-IP-ADDRESS]:8461 (replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP address).
