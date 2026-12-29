---
site: https://www.scummvm.org/
source: https://github.com/linuxserver/docker-scummvm
screenshots: [Game]
keywords: [scummvm, adventure games, point and click, retro gaming, games, lucasarts]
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

# ScummVM

ScummVM runs classic point-and-click adventure and role-playing games, as long as you have their data files. This app runs the desktop version of ScummVM on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Hundreds of classic adventure games
- Save and load anywhere
- Graphics filters and scaling
- Freeware games you can download
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7888 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own game files into the home folder and add the game in ScummVM.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7888` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
