---
site: https://foundryvtt.com/
source: https://github.com/felddy/foundryvtt-docker
keywords: [tabletop, rpg, dnd, virtual tabletop, games, Roll20]
screenshots: [A scene with dynamic lighting]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: FOUNDRY_RELEASE_URL
    group: Download
    default: ""
    description: >-
      A timed download link from your foundryvtt.com profile,
      instead of your user name and password.
  - name: FOUNDRY_LICENSE_KEY
    group: Download
    default: ""
    description: >-
      Your license key, if you have several or don't want it
      fetched.
  - name: FOUNDRY_HOSTNAME
    group: Network
    default: ""
    description: >-
      Your public address, shown in invitation links.
  - name: FOUNDRY_LOCAL_HOSTNAME
    group: Network
    default: ""
    description: >-
      Your ZimaOS IP, shown in local invitation links.
  - name: FOUNDRY_PROXY_PORT
    group: Network
    default: ""
    description: >-
      The port players use when Foundry is behind a reverse proxy,
      like 443.
  - name: FOUNDRY_PROXY_SSL
    group: Network
    default: "false"
    description: >-
      Set true when the reverse proxy uses https.
  - name: FOUNDRY_WORLD
    group: Game
    default: ""
    description: >-
      The world to start right away.
  - name: FOUNDRY_LANGUAGE
    group: Game
    default: ""
    description: >-
      The default language, like fr-FR.core (needs the language
      module).
  - name: FOUNDRY_CSS_THEME
    group: Game
    default: "dark"
    description: >-
      Setup page theme: dark, fantasy or scifi.
  - name: FOUNDRY_COMPRESS_WEBSOCKET
    group: Advanced
    default: "false"
    description: >-
      Set true to compress game data sent to players.
  - name: FOUNDRY_MINIFY_STATIC_FILES
    group: Advanced
    default: "false"
    description: >-
      Set true to send smaller script files.
  - name: FOUNDRY_TELEMETRY
    group: Advanced
    default: ""
    description: >-
      true or false for Foundry's anonymous usage data.
  - name: CONTAINER_CACHE
    group: Advanced
    default: "/data/container_cache"
    description: >-
      Where the downloaded Foundry zip is kept, so updates of the
      app don't download it again.
---

# Foundry VTT

Foundry Virtual Tabletop runs your role-playing games in the browser: maps, tokens, dynamic lighting, dice, character sheets, audio and video chat. This container downloads Foundry with your foundryvtt.com account, so you need a Foundry license, bought once.

## Features

- Maps with walls, fog of war and dynamic lighting
- Hundreds of game systems, like D&D 5e and Pathfinder
- Thousands of add-on modules
- Built-in audio, video and text chat
- Players join from any browser, no install

## How to use

1. Set FOUNDRY_USERNAME and FOUNDRY_PASSWORD to your foundryvtt.com login.
2. Set FOUNDRY_ADMIN_KEY to a password for the setup page.
3. Start the app, open Foundry and accept the license, then add a game system and a world.

## Before you install

Foundry VTT is paid software. You need a license from foundryvtt.com; the app downloads Foundry with your account (FOUNDRY_USERNAME and FOUNDRY_PASSWORD) on the first start.

Set FOUNDRY_ADMIN_KEY, or anyone on your network can open the setup page. Players only need the address and the world's own player passwords.
