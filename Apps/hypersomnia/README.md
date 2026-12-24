---
site: https://hypersomnia.io
source: https://github.com/TeamHypersomnia/Hypersomnia
keywords: [game server, gaming, multiplayer, shooter, dedicated server, game]
services:
  - { name: Game server, path: /, icon: server }
variables:
  - name: HYPERSOMNIA_MAP_CYCLE
    group: Maps
    default: "de_cyberaqua,de_silo,fy_minilab"
    description: >-
      The maps that follow each other, separated by commas. One map alone stays; * plays every map on disk. Add a game mode after a space, like fy_iceworld bomb_defusal.
  - name: HYPERSOMNIA_MAP_CYCLE_RANDOM
    group: Maps
    default: "on"
    description: >-
      off plays the map cycle in its order instead of shuffled.
  - name: HYPERSOMNIA_MAP_CYCLE_ADD_CUSTOM_MAPS
    group: Maps
    default: "off"
    description: >-
      on adds every map in the custom/maps folder to the map cycle.
  - name: HYPERSOMNIA_MAP
    group: Maps
    default: ""
    description: >-
      The map to start on.
  - name: HYPERSOMNIA_ADMINS
    group: Access
    default: ""
    description: >-
      Admin accounts with full rights, separated by commas (steam_... or 0x..., from Settings, Account in the game).
  - name: HYPERSOMNIA_PASSWORD
    group: Access
    default: ""
    description: >-
      Only players who know this password can join.
  - name: HYPERSOMNIA_ALLOWED_ACCOUNTS
    group: Access
    default: ""
    description: >-
      Only these accounts (and the admins) can join, separated by commas.
  - name: HYPERSOMNIA_SPECTATOR
    group: Access
    default: ""
    description: >-
      One account that may always join, only to watch (for a caster or stream).
  - name: HYPERSOMNIA_SLOTS
    group: Server
    default: ""
    description: >-
      Players per server, at most 58.
  - name: HYPERSOMNIA_BROWSER_PLAYERS
    group: Server
    default: "on"
    description: >-
      off turns browser players and their port off.
  - name: HYPERSOMNIA_SERVER_LIST
    group: Server
    default: "on"
    description: >-
      off keeps the server off the public server list (browser players then can't join), or the address of your own masterserver.
  - name: HYPERSOMNIA_DAILY_UPDATE
    group: Server
    default: "03:00"
    description: >-
      When the server updates itself every day, or off.
  - name: HYPERSOMNIA_TIME_ZONE
    group: Server
    default: ""
    description: >-
      Where the server is, like Europe/Berlin. Happy hours follow it.
  - name: HYPERSOMNIA_CONFIG
    group: Server
    default: ""
    description: >-
      Any other setting, as JSON like a file in conf.d.
  - name: HYPERSOMNIA_SERVER_PRIVATE_KEY
    group: Server
    default: ""
    description: >-
      The server key, instead of the file the server makes on first start.
  - name: HYPERSOMNIA_GAME_SPEED
    group: Game
    default: "0.75"
    description: >-
      The whole game's speed, 0.5 to 1.5. 1 is the original Hypersomnia.
  - name: HYPERSOMNIA_BULLET_SPEED
    group: Game
    default: ""
    description: >-
      The bullets' own speed, 0.5 to 1.5. Empty follows the game speed.
  - name: HYPERSOMNIA_ZOOM
    group: Game
    default: ""
    description: >-
      Camera zoom for everyone, 0.5 to 1.5. Empty uses the map's own.
  - name: HYPERSOMNIA_FRIENDLY_FIRE
    group: Game
    default: "off"
    description: >-
      on lets teammates hurt each other.
  - name: HYPERSOMNIA_FREEZE_TIME
    group: Game
    default: "on"
    description: >-
      off starts rounds right away.
  - name: HYPERSOMNIA_BOT_QUOTA
    group: Bots
    default: ""
    description: >-
      How many bots, 0 for none. Empty uses the map's own number.
  - name: HYPERSOMNIA_BOT_DIFFICULTY
    group: Bots
    default: "PROGRESSIVE"
    description: >-
      VERY_EASY, EASY, MEDIUM, HARD or PROGRESSIVE.
  - name: HYPERSOMNIA_DISCORD_WEBHOOK
    group: Notifications
    default: ""
    description: >-
      A Discord webhook for joins and match results.
  - name: HYPERSOMNIA_TELEGRAM_BOT_TOKEN
    group: Notifications
    default: ""
    description: >-
      A Telegram bot token for short join notices (with HYPERSOMNIA_TELEGRAM_CHANNEL).
  - name: HYPERSOMNIA_TELEGRAM_CHANNEL
    group: Notifications
    default: ""
    description: >-
      The Telegram channel for those notices, like @my_server_joins.
  - name: HYPERSOMNIA_TOURNAMENT
    group: Tournament
    default: ""
    description: >-
      Run a tournament for this many players.
  - name: HYPERSOMNIA_TOURNAMENT_TEAM_SIZE
    group: Tournament
    default: "1"
    description: >-
      2 for 2v2 and so on.
  - name: HYPERSOMNIA_TOURNAMENT_MAPS
    group: Tournament
    default: ""
    description: >-
      One map per round, the final last, separated by commas.
  - name: HYPERSOMNIA_TOURNAMENT_NAME
    group: Tournament
    default: ""
    description: >-
      Shown on the live results page and in the results.
  - name: HYPERSOMNIA_TOURNAMENT_PAGE
    group: Tournament
    default: ""
    description: >-
      TCP port of the live results page. Set it to 7668 to use the published port, or off.
  - name: HYPERSOMNIA_TOURNAMENT_RESULTS_WEBHOOK
    group: Tournament
    default: ""
    description: >-
      Gets the results in one POST when the tournament is over.
---

# Hypersomnia

Hypersomnia is a free, open-source multiplayer top-down shooter, written in C++ without a game engine. This app runs a dedicated Hypersomnia server, so you and your friends can play duels, team matches, bomb defusal and tournaments on your own box. Players join from the game (Steam, Windows, Linux, macOS) or straight from the browser at [play.hypersomnia.io](https://play.hypersomnia.io).

## Features

- Dedicated server that shows up on the public server list
- Players join from the desktop game or the browser
- Map cycle with official and community maps, plus your own custom maps
- Bots with five difficulty levels
- Password, allowed accounts, admins and bans
- Tournaments with a live results page
- Updates itself every day

## How to use

1. Start the app and wait about a minute while it downloads maps.
2. Open the game or play.hypersomnia.io and find your server name on the server list, or connect to your ZimaOS IP with port 7668.
3. To make yourself an admin, copy your account id in the game (Settings, Account) and add `HYPERSOMNIA_ADMINS` from the Variables tab. Press Esc on the server for the admin panel.

## Before you install

This is a game server with no web page; opening the app shows nothing. The game port is UDP 7668 and browser players use UDP 7669. The server tells the server list these numbers, so keep `HYPERSOMNIA_PORT=7668` and `HYPERSOMNIA_WEB_PORT=7669` and don't change the published ports. For players outside your home, forward UDP 7668 and 7669 in your router. The server needs outgoing UDP 8430 to reach the server list. Settings files go in `conf.d/` in the app's data folder; changes made in the in-game admin panel win over files and variables (see upstream's [server guide](https://github.com/TeamHypersomnia/Hypersomnia/blob/master/README_SERVER.md)). The image is amd64 only.
