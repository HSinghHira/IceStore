---
site: https://shadps4.net/
source: https://github.com/linuxserver/docker-shadps4
keywords: [shadps4, emulator, playstation 4, ps4, games]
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

# shadPS4

shadPS4 is an early, open-source emulator for PlayStation 4 games. This app runs it on your home server and shows it in a browser tab. Many games do not work yet, and the ones that do need a strong processor and a GPU.

## Features

- Runs a growing list of PlayStation 4 games
- Qt launcher to manage your game folder
- Uses a GPU when one is passed to the app
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8515 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your own dumped games into the home folder and add that folder in the shadPS4 launcher.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8515` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
