---
site: https://gitlab.melroy.org/melroy/winegui
source: https://github.com/linuxserver/docker-winegui
keywords: [winegui, wine, windows apps, windows programs, compatibility]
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

# WineGUI

WineGUI is a friendly front end for Wine. It makes Wine machines (bottles) for Windows programs and installs and starts them for you. This app runs the desktop version of WineGUI on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Makes and manages Wine bottles
- Installs Windows programs from setup files
- Windows version and settings per bottle
- Winetricks built in
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7879 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Make a new machine and run a Windows setup file from the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7879` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
