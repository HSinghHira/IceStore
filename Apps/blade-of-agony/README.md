---
site: https://boa.realm667.com/
source: https://github.com/linuxserver/docker-blade-of-agony
screenshots: [Village, Desert, Bunker]
keywords: [blade of agony, wolfenstein, fps, game, gzdoom, shooter]
variables:
  - name: CUSTOM_USER
    group: Login
    default: "zima"
    description: >-
      The username for the web desktop.
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first start, shown
      in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# Blade of Agony

Wolfenstein - Blade of Agony is a free, story-driven Second World War shooter on the GZDoom engine, inspired by Wolfenstein and Doom. This app runs the desktop version of Blade of Agony on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- A full free game with three chapters
- Story missions and cut scenes
- Built on the GZDoom engine
- Save games anywhere
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7894 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Start a new game. A mouse works best.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7894` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
