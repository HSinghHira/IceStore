---
site: https://factorio.com/
source: https://github.com/factoriotools/factorio-docker
keywords: [game server, gaming, multiplayer, game]
services:
  - { name: Game server, path: /, icon: server }
variables:
  - name: SAVE_NAME
    group: Saves
    default: ""
    description: >-
      The save to load or make, without .zip. Empty loads the
      latest save.
  - name: LOAD_LATEST_SAVE
    group: Saves
    default: "true"
    description: >-
      false loads SAVE_NAME instead of the newest save.
  - name: GENERATE_NEW_SAVE
    group: Saves
    default: "false"
    description: >-
      true makes a new map called SAVE_NAME if it doesn't
      exist.
  - name: PRESET
    group: Saves
    default: ""
    description: >-
      Map preset for new maps: default, rich-resources,
      marathon, death-world, railworld...
  - name: USERNAME
    group: factorio.com
    default: ""
    description: >-
      Your factorio.com user name, for updating mods (and for
      a public server listing, set in server-settings.json
      too).
  - name: TOKEN
    group: factorio.com
    default: ""
    description: >-
      Your factorio.com token (from your profile page), for
      updating mods.
  - name: UPDATE_MODS_ON_START
    group: Mods
    default: ""
    description: >-
      true updates mods from the mod portal on each start
      (needs USERNAME and TOKEN).
  - name: UPDATE_IGNORE
    group: Mods
    default: ""
    description: >-
      Mods to leave out of updates, comma separated.
---

# Factorio

Factorio is a game about building and running automated factories. This app runs a headless Factorio dedicated server, so you and your friends can play the same map together whenever you like, even when the host's computer is off. It makes a new map on the first start, autosaves, and keeps your saves, settings and mods in one folder.

## Features

- Dedicated server that runs around the clock
- Makes a new map on the first start and autosaves
- Space Age expansion on or off
- Mods, scenarios and map presets
- Admin, ban and whitelist files
- RCON for remote commands

## How to use

1. Start the app and wait until the log says the game is ready.
2. In Factorio, choose Multiplayer, Connect to address, and enter your ZimaOS IP and port 7193.
3. Change the server name, password and other settings in config/server-settings.json, then restart the app.

## Before you install

Every player needs their own copy of Factorio. With Space Age on (the default), every player also needs Space Age; set DLC_SPACE_AGE to false for the base game.

Players at home connect to your ZimaOS IP and port 7193. For friends elsewhere, forward UDP port 7193 on your router. Set a game password in config/server-settings.json first.
