---
source: https://github.com/seansegal/tincisnotcatan
keywords: [board game, catan, multiplayer, games, Settlers of Catan]
services:
  - { name: Game, path: /home, icon: globe }
---

# TINCatan

TINCatan ("tinc is not catan") is an online version of the Settlers of Catan board game, made as a student project at Brown University. Start a game, send the address to your friends and play together in your browsers, with optional advanced economy rules.

## Features

- 2 to 4 players in the browser, no accounts
- Pick the number of players and the points needed to win
- Optional advanced economy rules
- Trading between players and with the bank
- In-game chat

## How to use

1. Open `http://[ZIMAOS-IP-ADDRESS]:7274` and type a player name.
2. Click Create Game, pick the players and points, and start it.
3. Your friends open the same address, type their names and click Join Game next to your game.

## Before you install

There is nothing to set. The game has no accounts or passwords, so anyone who can open `http://[ZIMAOS-IP-ADDRESS]:7274` can join a game; keep it on your home network. Games are kept in memory only, so restarting the app ends every running game. Upstream has no releases, so this app is built from its latest code (commit f7d098c from 2023). It starts in a few seconds.
