---
site: https://shotcut.org/
source: https://github.com/linuxserver/docker-shotcut
screenshots: [Editor]
keywords: [shotcut, video editor, video, editing]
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

# Shotcut

Shotcut is a free and open-source video editor that works with many formats, with a timeline, filters and effects. This app runs the desktop version of Shotcut on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Timeline editing with many formats
- Filters, transitions and audio mixing
- Edit videos that are on your ZimaOS storage
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7851 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use Shotcut in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7851` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. The image is for amd64 (x86) machines only.
