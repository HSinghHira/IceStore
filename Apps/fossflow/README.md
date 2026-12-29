---
site: https://abrar74774.github.io/FossFLOW/
source: https://github.com/Abrar74774/FossFLOW
screenshots: [Diagram editor]
keywords: [diagrams, isometric diagrams, network diagram, infrastructure, drawing, Visio]
variables:
  - name: HTTP_AUTH_USER
    group: Login
    default: ""
    description: >-
      A user name for a simple browser login in front of FossFLOW. Set it together with HTTP_AUTH_PASSWORD.
  - name: HTTP_AUTH_PASSWORD
    group: Login
    default: ""
    description: >-
      The password for that login. Both must be set, or the page stays open.
  - name: ENABLE_GIT_BACKUP
    group: Storage
    default: "false"
    description: >-
      Set to true to keep a Git history of the diagram folder, so older versions can be restored.
  - name: ENABLE_SERVER_STORAGE
    group: Storage
    default: "true"
    description: >-
      Set to false to keep diagrams only in each browser instead of on the server.
---

# FossFLOW

FossFLOW is a diagram editor for isometric (3D-looking) drawings of servers, networks and cloud setups. Drag icons onto the grid, connect them and export the picture, all in your browser.

## Features

- Isometric canvas with drag-and-drop icons
- Icon packs for AWS, Azure, Google Cloud and Kubernetes, plus your own
- Connectors, labels, rectangles and text boxes
- Saves diagrams on your server, or as JSON files
- Export as PNG or JSON; undo and redo
- Works offline once loaded

## How to use

1. Open FossFLOW from your dashboard.
2. Drag icons from the left panel onto the grid and connect them.
3. Click Save to keep the diagram on your server, or export it as a picture.

## Before you install

Nothing has to be set first. FossFLOW has no login of its own, so anyone on your network who opens `http://[ZIMAOS-IP-ADDRESS]:7293` can see and change the saved diagrams; add `HTTP_AUTH_USER` and `HTTP_AUTH_PASSWORD` in the app settings for a simple browser login. Diagrams saved to the server are kept in `/DATA/AppData/fossflow/diagrams`. Upstream only tags its images by commit, so this app is pinned to one build and is updated by hand. The app is ready a few seconds after it starts.
