---
site: https://zdoom.org/
source: https://github.com/linuxserver/docker-gzdoom
keywords: [gzdoom, doom, fps, retro gaming, games, wad]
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

# GZDoom

GZDoom is a modern source port for Doom-engine games, based on ZDoom, with an OpenGL renderer and scripting for mods. This app runs the desktop version of GZDoom on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Doom Heretic Hexen and more
- Modern graphics and mouse look
- Mods and WAD files
- Save games anywhere
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7893 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own WAD files into the home folder and start them in GZDoom.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7893` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
