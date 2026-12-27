---
site: https://mullvad.net/browser
source: https://github.com/linuxserver/docker-mullvad-browser
keywords: [mullvad, browser, privacy, tor, web browser]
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

# Mullvad Browser

Mullvad Browser is a privacy browser made with the Tor Project, built to reduce tracking and fingerprinting, to use with or without a VPN. This app runs the desktop version of Mullvad Browser on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Anti-fingerprinting from the Tor Browser
- Private browsing mode by default
- Browse from your server's network
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7853 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use Mullvad Browser in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7853` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
