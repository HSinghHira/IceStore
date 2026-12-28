---
site: https://github.com/linuxserver/docker-webstation
source: https://github.com/linuxserver/docker-webstation
keywords: [webstation, emulation, retro gaming, emulator, linux desktop, games]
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

# Webstation

Webstation is a light Linux desktop from linuxserver.io set up for emulation: it brings emulators and a game library together and streams them to a browser tab, with controller support. Use it to play your own retro games from any computer or tablet.

## Features

- Emulators and a game library on one desktop
- Controller support in the browser
- Light LXQt desktop on Ubuntu
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8516 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own game files into the home folder and open them from the desktop.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8516` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
