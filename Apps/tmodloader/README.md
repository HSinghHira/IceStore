---
site: https://github.com/Crosis47/tmodloader
source: https://github.com/Crosis47/tmodloader
screenshots: [Server dashboard]
keywords: [Terraria, tModLoader, game server, mods, Steam Workshop, multiplayer]
variables:
  - name: TMOD_WEB_ORIGIN
    group: Dashboard
    default: ""
    description: >-
      The exact browser address when you use a host name or
      reverse proxy.
  - name: TMOD_UPDATE_CHANNEL
    group: Updates
    default: ""
    description: >-
      stable or preview release channel.
  - name: TMOD_UPDATE_VERSION
    group: Updates
    default: ""
    description: >-
      Pin an exact tModLoader release.
  - name: TMOD_AUTO_UPDATE
    group: Updates
    default: "1"
    description: >-
      Set to 0 to stop updates on start.
---

# tModLoader

This app runs a tModLoader server, the mod loader for Terraria, with a web dashboard. See the server health, loaded mods and connected players, add mods from the Steam Workshop, change the world and settings, and make or restore backups from your browser. The game and dashboard update themselves on start.

## Features

- Web dashboard with server health, mods and players
- Steam Workshop mods and mod profiles
- World settings, password and configuration from the browser
- Backups and restores of your worlds
- Player history and bans
- Automatic updates of tModLoader on start

## How to use

1. Open the app's log in ZimaOS and copy the one-time setup code.
2. Open http://[ZIMAOS-IP-ADDRESS]:8625 and type the setup code.
3. Choose an admin token and save it in your password manager.
4. Pick your mods and world, then join in tModLoader with port 8626 and your ZimaOS IP address.

## Before you install

The game server waits until you finish the setup in the dashboard. Players join with port 8626 and your ZimaOS IP address. To play from outside your home, forward that port on your router. More settings are in the Variables tab; add them in the app settings.
