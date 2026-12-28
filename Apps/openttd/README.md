---
site: https://www.openttd.org/
source: https://github.com/OpenTTD/OpenTTD
screenshots: [Game in progress]
keywords: [game server, transport tycoon, multiplayer, simulation, strategy game, trains]
variables:
  - name: DEBUG
    group: Server
    default: ""
    description: >-
      OpenTTD debug levels, like net=3.
---

# OpenTTD Server

OpenTTD is the open-source game inspired by Transport Tycoon Deluxe. Build railways, roads, airports and harbours, carry passengers and goods and grow your company. This app runs a dedicated multiplayer server that stays on, so you and your friends can join from the OpenTTD game on any computer and play together.

## Features

- Dedicated multiplayer server that is always on
- Keeps the game when the server stops
- Autosaves
- Settings in openttd.cfg
- Admin port for server tools

## How to use

1. Install OpenTTD on your computer from openttd.org.
2. Open Multiplayer, click Add Server and type your ZimaOS IP address with port 8379.
3. Join the game.
4. Change server settings in openttd.cfg in the app's data folder, then restart the app.

## Before you install

This is a game server with no web page. Join it from the OpenTTD game with your ZimaOS IP address and port 8379. To play over the internet, forward port 8379 (TCP and UDP) on your router to this box.
