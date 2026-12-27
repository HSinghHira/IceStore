---
site: https://github.com/linuxserver/docker-webtop
source: https://github.com/linuxserver/docker-webtop
keywords: [webtop, linux desktop, kde, ubuntu, remote desktop]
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

# Webtop

Webtop is a full Ubuntu KDE Plasma desktop, with a browser, terminal and file manager, where you can install more apps. This app runs the desktop version of Webtop on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- A whole Linux desktop with KDE Plasma
- Terminal with sudo to install more apps
- Files on your ZimaOS storage under /DATA
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7848 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use Webtop in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7848` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
