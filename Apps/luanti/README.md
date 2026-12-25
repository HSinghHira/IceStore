---
site: https://www.luanti.org/
source: https://github.com/luanti-org/luanti
keywords: [game server, voxel, block game, multiplayer, Minetest, Minecraft]
services:
  - { name: Game server, path: /, icon: server }
variables:
  - name: CREATIVE_MODE
    group: Game
    default: "false"
    description: >-
      Set to true for creative mode with every block free.
  - name: ENABLE_DAMAGE
    group: Game
    default: "true"
    description: >-
      Set to false so players can't get hurt.
  - name: MAX_USERS
    group: Server
    default: "15"
    description: >-
      The most players who can be online at once.
  - name: DEFAULT_GAME
    group: Game
    default: "minetest_game"
    description: >-
      The game for the world. Put other games in the games folder of the app first.
  - name: DEFAULT_PASSWORD
    group: Server
    default: ""
    description: >-
      A password new players must type the first time they join.
  - name: SERVER_DESCRIPTION
    group: Server
    default: "A Luanti server"
    description: >-
      A short description of your server.
  - name: MOTD
    group: Server
    default: "Welcome!"
    description: >-
      The message players see when they join.
---

# Luanti

Luanti (formerly Minetest) is a free, open source voxel game engine. This app runs a Luanti server with Minetest Game, so you and your friends can build and explore one shared world from the free Luanti app on Windows, macOS, Linux and Android.

## Features

- Minetest Game included, ready to play
- Survival or creative mode
- One shared world, saved in the app folder
- Add more games and mods to the app folder
- Free Luanti apps for Windows, macOS, Linux and Android

## How to use

1. Install the free Luanti app on your computer or phone.
2. Choose Join Game and enter your ZimaOS IP address and port 7818.
3. Sign in with the ADMIN_NAME player name and pick a password the first time.

## Before you install

There is no web page: this is a game server. Players connect with the free Luanti app. The first player to join with the ADMIN_NAME name (admin unless you change it) chooses its password, so join as that player first.
