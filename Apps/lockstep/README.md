---
source: https://github.com/smiei/lockstep
keywords: [pokemon, nuzlocke, games, tracker, gaming]
screenshots: [Team, Encounters, Battle and catch, Infinite Fusion team]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: Health, path: /api/health, icon: server }
variables:
  - name: LOCKSTEP_ACCOUNTS
    group: Accounts
    default: ""
    description: >-
      Empty: a fresh install asks once on its first start. off: no
      accounts and no question. on: everybody must log in; more people
      join with the invite code from Settings.
  - name: DEFAULT_LANGUAGE
    group: Look
    default: ""
    description: >-
      The language a browser tab starts in: de, en, fr, es or it.
      Empty follows the device language. A language picked in the app
      always wins.
  - name: DEFAULT_SHELL_COLOR
    group: Look
    default: "green"
    description: >-
      The colour every device starts with: green, red, blue or yellow.
      Also colours the app icon. Each device can still pick its own.
  - name: LOCKSTEP_SYNC
    group: Auto-tracking
    default: ""
    description: >-
      off switches auto-tracking from the game off for the whole
      install. Empty leaves it on.
  - name: TRAINER_SPRITES
    group: Artwork
    default: ""
    description: >-
      off skips downloading the boss trainer pictures.
  - name: COVERS
    group: Artwork
    default: ""
    description: >-
      off skips downloading the game covers.
  - name: STEAMGRIDDB_API_KEY
    group: Artwork
    default: ""
    description: >-
      Your own SteamGridDB API key, so ROM hacks and Infinite Fusion
      get covers too. Without it they show a drawn tile.
  - name: CUSTOM_GAMES_DIR
    group: Storage
    default: ""
    description: >-
      Where games imported in the app are saved. Empty keeps them in
      custom-games next to the database, in the db folder.
---

# Lockstep

Lockstep tracks Pokemon Nuzlocke runs, alone or as a SoulLink with 2 to 4 friends. Encounters, the team, deaths, level caps and catch rates show up live on every phone and laptop at the table. It is an unofficial, non-commercial fan project.

## Features

- SoulLink for 2 to 4 players, or a solo Nuzlocke
- Every main game from Gen 1 to 9, many ROM hacks and Infinite Fusion
- Encounters per route, team, box and graveyard, with links between partners
- Next level cap, type matchups and catch rates in battle
- Auto-tracking from RetroArch, mGBA, BizHawk and DeSmuME
- Optional accounts with an invite code, backups in the app

## How to use

1. Open Lockstep from the ZimaOS dashboard and wait for the first start to finish downloading the artwork.
2. Choose accounts or no accounts, then start a new run and pick your game.
3. Share the address with your friends so everyone sees the same run.

## Before you install

- **The first start takes a few minutes.** The image has no Pokemon artwork in it; Lockstep downloads the sprites, badges, trainer pictures and game covers from the internet, then opens. They are kept in the app's folders, so later starts and updates are quick.
- **Accounts:** on the first visit Lockstep asks once whether you want accounts. Without them, everybody who can open the address sees every run. Set `LOCKSTEP_ACCOUNTS` to `off` or `on` to decide in advance.
- **Auto-tracking:** RetroArch needs nothing extra. The mGBA, BizHawk and DeSmuME scripts connect to port 7116 on your ZimaOS, and the scripts Lockstep gives you already have it filled in. The scripts need your ZimaOS IP address, not a domain name: a tunnel or web proxy only carries the web page.
- **Installing it as an app on a phone** needs HTTPS, for example a reverse proxy or Tailscale. Over plain http it works in the phone's browser.

Lockstep is at http://[ZIMAOS-IP-ADDRESS]:7115. Back up the `db` folder, or use **Back up all runs** in Settings.
