---
site: https://docker-minecraft-server.readthedocs.io/
source: https://github.com/itzg/docker-minecraft-server
keywords: [Minecraft, game server, Paper, Fabric, Forge, modpacks, multiplayer, Java Edition]
services:
  - { name: Game server, path: /, icon: server }
variables:
  - name: TYPE
    group: Server
    default: "VANILLA"
    description: >-
      The server type: VANILLA, PAPER, FABRIC, FORGE, NEOFORGE, PURPUR,
      SPIGOT and more.
  - name: VERSION
    group: Server
    default: "LATEST"
    description: >-
      The Minecraft version, like 1.21.4, or LATEST for the newest
      release.
  - name: OPS
    group: Players
    default: ""
    description: >-
      Player names with admin rights, separated by commas.
  - name: WHITELIST
    group: Players
    default: ""
    description: >-
      Only these players may join, separated by commas.
  - name: ENABLE_WHITELIST
    group: Players
    default: "false"
    description: >-
      Turn the whitelist on.
  - name: MAX_PLAYERS
    group: Players
    default: "20"
    description: >-
      Most players at once.
  - name: MOTD
    group: World
    default: ""
    description: >-
      The message shown in the server list.
  - name: DIFFICULTY
    group: World
    default: "easy"
    description: >-
      peaceful, easy, normal or hard.
  - name: MODE
    group: World
    default: "survival"
    description: >-
      survival, creative, adventure or spectator.
  - name: LEVEL
    group: World
    default: "world"
    description: >-
      The world folder name.
  - name: SEED
    group: World
    default: ""
    description: >-
      The world seed for a new world.
  - name: PVP
    group: World
    default: "true"
    description: >-
      Players can hurt each other.
  - name: ONLINE_MODE
    group: Players
    default: "true"
    description: >-
      Check players against Mojang accounts. Keep true.
  - name: VIEW_DISTANCE
    group: Performance
    default: ""
    description: >-
      How far players see, in chunks.
  - name: MODRINTH_PROJECTS
    group: Mods
    default: ""
    description: >-
      Modrinth mods or plugins to install, separated by commas.
  - name: MODRINTH_MODPACK
    group: Mods
    default: ""
    description: >-
      A Modrinth modpack to install.
  - name: CF_API_KEY
    group: Mods
    default: ""
    description: >-
      Your CurseForge API key, for CurseForge modpacks.
  - name: CF_PAGE_URL
    group: Mods
    default: ""
    description: >-
      The CurseForge modpack page to install, with TYPE=AUTO_CURSEFORGE.
  - name: RCON_PASSWORD
    group: Console
    default: ""
    description: >-
      The RCON password. A random one is made when empty.
  - name: ICON
    group: World
    default: ""
    description: >-
      A picture address for the server icon.
---

# Minecraft Server

This is the widely used itzg Docker image for a Minecraft Java Edition server. Pick the server type (Vanilla, Paper, Fabric, Forge, NeoForge, Purpur and more) and the version, and it downloads and sets everything up on start. Mods and modpacks from Modrinth and CurseForge, plugins, whitelists and server settings are all handled with simple variables.

## Features

- Vanilla, Paper, Purpur, Fabric, Forge, NeoForge, Spigot and more
- Any Minecraft version, or always the newest
- Modpacks and mods from Modrinth and CurseForge
- Whitelist, ops, difficulty, game mode and all server.properties settings as variables
- Safe shutdown and an RCON console built in

## How to use

1. Start the app and wait until the log says Done (the first start downloads the server).
2. In Minecraft, go to Multiplayer and add a server with the address [ZIMAOS-IP-ADDRESS]:7925.
3. Add TYPE (like PAPER or FABRIC) or VERSION in the app settings and restart to switch versions or loaders.

## Before you install

This is a Minecraft Java Edition server; Bedrock (phones, consoles) can't join it. Installing it means you accept the [Minecraft EULA](https://aka.ms/MinecraftEULA) (`EULA=TRUE`). Players connect to `[ZIMAOS-IP-ADDRESS]:7925`; there is no web page. The first start downloads the server and takes a few minutes. Pick the server type with `TYPE` and the version with `VERSION`; all other settings, mods and modpacks are variables listed below. Give it enough memory with `MEMORY` (2G for a few players, more for modpacks).
