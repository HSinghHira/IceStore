---
site: https://rustdesk.com/
source: https://github.com/linuxserver/docker-rustdesk
screenshots: [Connect to a remote desktop]
keywords: [rustdesk, remote desktop, remote control, TeamViewer, AnyDesk, remote access]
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

# RustDesk

RustDesk is a free, open-source remote desktop app, like TeamViewer or AnyDesk. This app runs the RustDesk client on your home server and shows it in a browser tab, so you can reach your other computers from any device without installing anything. Pair it with the RustDesk Server app to use your own relay.

## Features

- Control other computers that run RustDesk
- Works with the public servers or your own RustDesk Server
- File transfer and clipboard sharing
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8514 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Type the ID of the computer you want to reach in RustDesk and connect.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8514` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
