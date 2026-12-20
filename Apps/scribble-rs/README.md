---
source: https://github.com/scribble-rs/scribble.rs
keywords: [drawing game, pictionary, multiplayer, games, skribbl.io]
screenshots: [Drawing round]
services:
  - { name: Game, path: /, icon: globe }
variables:
  - name: LOBBY_SETTING_DEFAULTS_LANGUAGE
    group: Lobby defaults
    default: "english"
    description: >-
      The word list picked when a lobby is made: english, english_gb,
      german, french, italian, dutch, polish, russian, ukrainian,
      arabic, hebrew, persian or indonesian.
  - name: LOBBY_SETTING_DEFAULTS_DRAWING_TIME
    group: Lobby defaults
    default: "120"
    description: >-
      Seconds to draw each word (60 to 300).
  - name: LOBBY_SETTING_DEFAULTS_ROUNDS
    group: Lobby defaults
    default: "4"
    description: >-
      How many rounds a game has (1 to 20).
  - name: LOBBY_SETTING_DEFAULTS_MAX_PLAYERS
    group: Lobby defaults
    default: "24"
    description: >-
      The most players in a lobby (2 to 24).
  - name: LOBBY_SETTING_DEFAULTS_PUBLIC
    group: Lobby defaults
    default: "false"
    description: >-
      true lists new lobbies on the start page so anyone can join.
  - name: LOBBY_SETTING_DEFAULTS_WORDS_PER_TURN
    group: Lobby defaults
    default: "3"
    description: >-
      How many words the drawer picks from (1 to 6).
  - name: LOBBY_SETTING_DEFAULTS_CUSTOM_WORDS_PER_TURN
    group: Lobby defaults
    default: "3"
    description: >-
      How many of those come from your own words when you add some.
  - name: LOBBY_SETTING_DEFAULTS_CLIENTS_PER_IP_LIMIT
    group: Lobby defaults
    default: "2"
    description: >-
      How many players may join from one IP address. Raise it when
      everybody plays from the same home network.
  - name: LOBBY_SETTING_DEFAULTS_SCORE_CALCULATION
    group: Lobby defaults
    default: "chill"
    description: >-
      How points are given: chill or competitive.
  - name: LOBBY_SETTING_BOUNDS_MAX_MAX_PLAYERS
    group: Limits
    default: "24"
    description: >-
      The highest player limit a lobby may choose.
  - name: LOBBY_SETTING_BOUNDS_MAX_CLIENTS_PER_IP_LIMIT
    group: Limits
    default: "24"
    description: >-
      The highest players-per-IP limit a lobby may choose.
  - name: LOBBY_CLEANUP_INTERVAL
    group: Clean-up
    default: "90s"
    description: >-
      How often empty lobbies are closed. 0 turns clean-up off.
  - name: LOBBY_CLEANUP_PLAYER_INACTIVITY_THRESHOLD
    group: Clean-up
    default: "75s"
    description: >-
      How long a player may be gone before they no longer keep a
      lobby open.
  - name: ROOT_PATH
    group: Network
    default: ""
    description: >-
      Serve the game under a sub-path behind a reverse proxy, like
      scribble.
  - name: ROOT_URL
    group: Network
    default: ""
    description: >-
      Your public address, like https://draw.example.com. Only used
      for link previews.
  - name: CORS_ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Other websites allowed to call the API, separated by commas.
---

# Scribble.rs

Scribble.rs is a multiplayer drawing and guessing game for the browser. One player draws a word, everybody else guesses it in the chat. There are no ads and no accounts, and nothing is stored: lobbies live only in memory.

## Features

- Private lobbies you share with a link, or public ones on the start page
- Up to 24 players per lobby
- Word lists in English, German, French, Italian, Dutch, Polish, Russian, Ukrainian, Arabic, Hebrew, Persian and Indonesian
- Your own words, mixed in with the list or on their own
- Choose drawing time, rounds and how many words to pick from
- Pen, fill bucket, colours and sizes; works on phones and tablets

## How to use

1. Open Scribble.rs from the ZimaOS dashboard.
2. Pick your name, language and settings, then create a lobby.
3. Send the lobby link to your friends and start drawing.

## Before you install

- **Nothing is saved.** Lobbies end a short while after the last player leaves, and a restart ends every game.
- **Playing from one home network:** only 2 players may join from one IP address by default. Raise the limit in the lobby settings, or set `LOBBY_SETTING_DEFAULTS_CLIENTS_PER_IP_LIMIT`.
- **Friends outside your home** need a reverse proxy or tunnel in front of port 7119 that passes WebSockets through.

Every other setting is optional and listed in the Variables tab. To use one, add it in the app settings with your value; a setting you leave out keeps its default.

Scribble.rs is at http://[ZIMAOS-IP-ADDRESS]:7119.
