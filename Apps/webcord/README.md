---
site: https://github.com/SpacingBat3/WebCord
source: https://github.com/linuxserver/docker-webcord
keywords: [webcord, discord, chat, client]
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

# WebCord

WebCord is a privacy-minded Discord client built around the Discord web app. This app runs the desktop version of WebCord on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Discord with privacy settings
- Blocks Discord tracking
- Your session stays on your home server
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7692 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use WebCord in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7692` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
