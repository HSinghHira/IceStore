---
site: https://arma3.com/
source: https://github.com/BrettMayson/Arma3Server
keywords: [arma 3, game server, dedicated server, steam, milsim, multiplayer, BattlEye]
variables:
  - name: ARMA_ADMIN_PASSWORD
    group: Server
    default: ""
    description: >-
      Admin password for the starter config. Blank makes one.
  - name: ARMA_CONFIG
    group: Server
    default: "main.cfg"
    description: >-
      Config file in /arma3/server/configs.
  - name: ARMA_PROFILE
    group: Server
    default: "main"
    description: >-
      Profile name.
  - name: ARMA_PARAMS
    group: Server
    default: ""
    description: >-
      Extra Arma command line parameters.
  - name: ARMA_LIMITFPS
    group: Server
    default: "1000"
    description: >-
      Server frame limit.
  - name: ARMA_CDLC
    group: Content
    default: ""
    description: >-
      Creator DLC to load, separated by semicolons (e.g. ws;vn).
  - name: MODS_PRESET
    group: Content
    default: ""
    description: >-
      Path of an Arma 3 Launcher preset HTML file.
  - name: MODS_LOCAL
    group: Content
    default: "true"
    description: >-
      Load the mods folder.
  - name: HEADLESS_CLIENTS
    group: Server
    default: "0"
    description: >-
      Number of headless clients.
  - name: ARMA_BINARY
    group: Server
    default: "./arma3server_x64"
    description: >-
      Server binary (arma3serverprofiling_x64 for profiling).
  - name: CLEAR_KEYS
    group: Content
    default: "true"
    description: >-
      Clear the keys folder on each start.
---

# Arma 3 Server

This app runs a dedicated server for the military game Arma 3. On every start it signs in to Steam, downloads or updates the Linux server files and any creator DLC you list, loads mods from its mods folders and starts the server with your config. Players join with the ZimaOS address and port 8401.

## Features

- Downloads and updates the server on every restart
- Creator DLC support
- Local mods, server-only mods and launcher presets
- Headless clients for AI performance
- Starter config with its own admin password
- Missions folder you can fill from the Files app

## How to use

1. Set STEAM_USER and STEAM_PASSWORD to a Steam account without Steam Guard, then start the app.
2. Wait for the download to finish (watch the app log).
3. Copy missions into /DATA/AppData/arma3-server/server/mpmissions with the Files app.
4. In Arma 3 use Direct Connect to [ZIMAOS-IP-ADDRESS] port 8401.

## Before you install

Before you install, set STEAM_USER and STEAM_PASSWORD to a Steam account that has Steam Guard turned off. A spare account is best. The app waits until both are set. The first start downloads about 10 GB, so it takes a while. The admin password is in the CREDENTIALS box of the app log. Type #login and the password in the game chat.
