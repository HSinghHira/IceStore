---
site: https://www.digikam.org/
source: https://github.com/linuxserver/docker-digikam
screenshots: [Albums, Image editor, Light table, Map]
keywords: [digikam, photo manager, photos, kde, face recognition]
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

# digiKam

digiKam is KDE's free and open-source photo management app, for importing, organising, tagging, searching and editing a large photo collection. This app runs the desktop version of digiKam on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Albums, tags, ratings and face recognition
- Raw support and an image editor
- Works with photos already on your ZimaOS storage
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7682 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use digiKam in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7682` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS. The image is for amd64 (x86) machines only.
