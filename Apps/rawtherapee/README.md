---
site: https://www.rawtherapee.com/
source: https://github.com/linuxserver/docker-rawtherapee
screenshots: [Editor, File browser, Editing]
keywords: [rawtherapee, raw, photo editor, photography]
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

# RawTherapee

RawTherapee is a free and open-source raw photo processor with strong tools for colour, detail and noise. This app runs the desktop version of RawTherapee on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Develops raw files from most cameras
- Non-destructive edits
- Batch queue for many photos
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7858 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use RawTherapee in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7858` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
