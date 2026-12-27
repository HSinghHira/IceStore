---
site: https://pcsx2.net/
source: https://github.com/linuxserver/docker-pcsx2
keywords: [pcsx2, emulator, playstation 2, ps2, retro gaming, games]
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

# PCSX2

PCSX2 is an emulator for PlayStation 2 games, with higher resolutions, save states and widescreen patches. This app runs the desktop version of PCSX2 on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- PlayStation 2 games
- Higher resolutions and widescreen
- Save states
- Game list with covers
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7885 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own BIOS and game files into the home folder and add them in PCSX2.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7885` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
