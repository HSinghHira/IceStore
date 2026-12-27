---
site: https://melonds.kuribo64.net/
source: https://github.com/linuxserver/docker-melonds
keywords: [melonds, emulator, nintendo ds, retro gaming, games]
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

# melonDS

melonDS is an emulator for Nintendo DS and DSi games that aims for accurate, fast emulation. This app runs the desktop version of melonDS on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Nintendo DS and DSi games
- Higher resolution 3D
- Save states
- Local wireless emulation
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7884 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own game files into the home folder and open them in melonDS.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7884` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
