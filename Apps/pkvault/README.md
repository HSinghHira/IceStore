---
site: https://github.com/Chnapy/PKVault
source: https://github.com/Chnapy/PKVault
screenshots: [Storage, Pokédex, Saves]
keywords: [pokemon, PKHeX, save editor, pokedex, games, storage, Pokemon Home]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LOG_FILE_COUNT_LIMIT
    group: Files
    default: "10"
    description: >-
      How many log files to keep.
  - name: BACKUP_FILE_COUNT_LIMIT
    group: Files
    default: ""
    description: >-
      How many backups to keep. Empty keeps them all.
---

# PKVault

PKVault is a Pokémon storage and save tool built on PKHeX. It reads your game saves from every generation, lets you move Pokémon and items between them, keeps Pokémon in its own boxes outside the saves, and builds one Pokédex from everything you own.

## Features

- Works with saves from the first games up to the newest
- Move Pokémon and items between saves
- Store Pokémon in banks and boxes outside your saves
- Convert Pokémon to another generation
- A Pokédex built from all your saves
- A backup before every change, and easy restore

## How to use

1. Copy your save files into /DATA/Documents/PKVault/saves with the Files app.
2. Open PKVault from the your dashboard.
3. In the settings, add /data/saves as a save folder.

## Before you install

Nothing needs to be set. Put your save files in `/DATA/Documents/PKVault/saves` with the Files app and add `/data/saves` as a save folder in PKVault. PKVault has no sign-in, so keep it on your home network. A backup is made before every change.
