---
site: https://duckstation.org/
source: https://github.com/linuxserver/docker-duckstation
screenshots: [Game list]
keywords: [duckstation, emulator, playstation, ps1, psx, retro gaming, games]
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

# DuckStation

DuckStation is an emulator for PlayStation 1 games that aims for accuracy, with higher resolutions, save states and controller support. This app runs the desktop version of DuckStation on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Plays PlayStation 1 games
- Higher resolutions and texture filtering
- Save states and memory cards
- Controller and keyboard mapping
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8509 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own game files and BIOS into the home folder and open them in DuckStation.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8509` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
