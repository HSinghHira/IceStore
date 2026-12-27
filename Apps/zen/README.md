---
site: https://zen-browser.app/
source: https://github.com/linuxserver/docker-zen
keywords: [zen browser, browser, web browser, firefox, privacy, remote browser]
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

# Zen Browser

Zen is a calm, privacy-minded web browser based on Firefox, with vertical tabs, split views and workspaces. This app runs the desktop version of Zen Browser on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Firefox engine with Firefox add-ons
- Vertical tabs and workspaces
- Split view for two pages at once
- Browse from your server's network
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7877 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Browse as usual; bookmarks and history stay on your server.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7877` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
