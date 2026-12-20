---
source: https://github.com/acidvegas/scrabble
keywords: [word game, board game, multiplayer, games, Scrabble]
screenshots: [Classic board, Lobby, Random board]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SCRABBLE_PUBLIC_URL
    group: Server
    default: ""
    description: >-
      The address people use to reach the game, like
      http://[ZIMAOS-IP-ADDRESS]:7034 or your own domain. Used for share
      links and share cards. Left out, the address in the browser is used.
---

# Scrabble

A self-hosted crossword tile game for 2 to 4 players. Make a room, share its 4-letter code, and play live in the browser on any phone or computer. Words are checked against the NWL2023 word list.

## Features

- Rooms with a short code for 2 to 4 players, plus spectators
- Computer opponents from easy (1) to very hard (100)
- Classic board and random board layouts
- Optional accounts with stats and a leaderboard
- Live updates, works on phones too

## How to use

1. Open Scrabble and create a room.
2. Share the room code with your friends on your network.
3. Wait for them to join, or add a computer player, and start.

## Before you install

Nothing needs setting first. Open http://[ZIMAOS-IP-ADDRESS]:7034, create a room and share its code; friends on your network join from the same address. Accounts are optional and only needed for stats and the leaderboard. Upstream publishes no image, so IceStore builds one from its release tag. Player accounts, stats and a daily backup are kept in the app's data folder.
