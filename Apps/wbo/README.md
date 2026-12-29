---
site: https://wbo.ophir.dev
source: https://github.com/lovasoa/whitebophir
screenshots: [Whiteboard, Shared board]
keywords: [whiteboard, drawing, collaboration, sketch, brainstorming, Miro, Excalidraw]
variables:
  - name: AUTH_SECRET_KEY
    group: Sign-in
    default: ""
    description: >-
      A secret to check sign-in tokens (JWT). Set it so only people with a
      token can use boards.
  - name: WBO_MODERATOR_REQUIRED_BOARDS
    group: Sign-in
    default: ""
    description: >-
      Board names, comma separated, that new visitors can only edit while
      a moderator is online.
  - name: WBO_BOARD_MODERATORS
    group: Sign-in
    default: ""
    description: >-
      Moderator groups, like team:secret1,secret2.
  - name: WBO_IP_SOURCE
    group: Server
    default: "remoteAddress"
    description: >-
      Where to read a visitor's IP. Behind a reverse proxy, set
      X-Forwarded-For.
  - name: WBO_BASE_PATH
    group: Server
    default: ""
    description: >-
      A URL prefix like /wbo, when it sits behind a reverse proxy under a
      path.
---

# WBO

WBO is a collaborative whiteboard in the browser. Open a board, send its link, and everyone can draw, write and add shapes on the same board at the same time. Boards are saved on your server as SVG files.

## Features

- Draw together in real time with pencil, shapes, lines, arrows and text
- Unlimited board size, with zoom and pan
- Named boards you can share with a link, or a random new board
- Boards saved as SVG files you can download
- Optional sign-in with JWT tokens and moderators
- Works on phones and tablets with touch

## How to use

1. Open WBO from the your dashboard.
2. Type a board name, or click to make a random board.
3. Share the board's address, with your ZimaOS IP, so others can join.

## Before you install

There is no login: anyone who can reach the app can open any board and draw on it. To limit that, set `AUTH_SECRET_KEY` and hand out JWT tokens, or use moderators (see the Variables tab and upstream's README). Boards are saved as SVG files in `/DATA/AppData/wbo/boards`. The app starts in a few seconds.
