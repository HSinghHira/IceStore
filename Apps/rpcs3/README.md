---
site: https://rpcs3.net/
source: https://github.com/linuxserver/docker-rpcs3
keywords: [rpcs3, emulator, playstation 3, ps3, games]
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

# RPCS3

RPCS3 is an open-source emulator and debugger for PlayStation 3 games. This app runs the desktop version of RPCS3 on your home server and shows it in a browser tab, so you can use it from any computer or tablet. PS3 games need a strong processor, and a GPU helps a lot.

## Features

- Plays PlayStation 3 games
- Installs the PS3 system software and your games
- Controller and keyboard mapping
- Uses a GPU when one is passed to the app
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8513 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy the PS3 system software and your own games into the home folder, then install them from RPCS3's File menu.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8513` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
