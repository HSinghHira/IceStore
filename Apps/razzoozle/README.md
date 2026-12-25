---
site: https://joehomeskillet.github.io/Razzoozle/
source: https://github.com/joehomeskillet/Razzoozle
screenshots: [Host lobby with PIN, Question on the big screen, Manager design tab, Player join screen]
keywords: [quiz, live quiz, trivia, classroom, game night, teams, Kahoot, Razzia, Quizizz]
services:
  - { name: Players, path: /, icon: globe }
  - { name: Host (manager), path: /manager, icon: globe }
variables:
  - name: BOOTSTRAP_ADMIN_PASSWORD
    group: Accounts
    default: ""
    description: >-
      The first admin's password. Made on the first start and shown in the CREDENTIALS box (kept in icestore/secrets.env). Only used while Razzoozle has no users yet.
  - name: MANAGER_PASSWORD
    group: Accounts
    default: ""
    description: >-
      The password a display or satellite screen gives to pair with a game, until one is set in the manager. Empty uses the admin password.
  - name: SATELLITE_TOKEN
    group: Accounts
    default: ""
    description: >-
      A token for the control-free kiosk view at /satellite/<gameId>?satellite=true&token=<token>. Empty turns that view off.
  - name: AI_KEY_ENCRYPTION_KEY
    group: Local AI images
    default: ""
    description: >-
      Encrypts the AI keys people save. Made on the first start (kept in icestore/secrets.env); do not change it afterwards.
  - name: COMFYUI_URL
    group: Local AI images
    default: "http://host.docker.internal:8188"
    description: >-
      Your ComfyUI server, for AI images in quizzes, like http://[ZIMAOS-IP-ADDRESS]:8188.
  - name: COMFYUI_WORKFLOW
    group: Local AI images
    default: ""
    description: >-
      Path to a ComfyUI workflow JSON file to use instead of the built-in one.
---

# Razzoozle

Razzoozle is a free and open source live quiz game for classrooms, events and game nights, like Kahoot. A host opens a game on the big screen, players join from their phones with a PIN, and faster correct answers score more. It is a fork of Razzia with a theme designer, achievements, team and solo play, a class mode for schools and seventeen question types. PostgreSQL runs inside this one app.

## Features

- Presenter screen and phone play with a PIN and QR code
- Seventeen question types, from single choice to math input
- Team mode, solo practice links and a class mode for schools
- Player avatars, 14 achievements, medals and an awards recap
- Live theme designer for colours, backgrounds and logo
- Projector and kiosk views, six languages

## How to use

1. Open the app log. The CREDENTIALS box shows the admin username and password.
2. Sign in at `http://[ZIMAOS-IP-ADDRESS]:7596/manager` and make a quiz.
3. Start a game. Players open `http://[ZIMAOS-IP-ADDRESS]:7596` and type the PIN, or scan the QR code.

## Before you install

The first admin's password is made on the first start and shown in the CREDENTIALS box in the app log.

Upstream publishes no image and its last release tag is months behind its code, so IceStore builds Razzoozle from upstream's source at one pinned commit. It runs on amd64 only.

IceStore also has Razzia, the quiz game Razzoozle is forked from. They are separate apps and can be installed side by side.
