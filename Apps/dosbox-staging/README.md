---
site: https://www.dosbox-staging.org/
source: https://github.com/linuxserver/docker-dosbox-staging
screenshots: [Adventure game, Strategy game, Space game]
keywords: [dosbox, dos, emulator, retro gaming, games, ms-dos]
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

# DOSBox Staging

DOSBox Staging is a modern continuation of DOSBox, the emulator that runs MS-DOS software, especially games. This app runs the desktop version of DOSBox Staging on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Runs MS-DOS games and programs
- Sound Blaster and MIDI emulation
- Shaders and aspect correction
- Mount folders as drives
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7892 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Copy your DOS games into the home folder and mount that folder as a drive.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7892` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
