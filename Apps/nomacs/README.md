---
site: https://nomacs.org/
source: https://github.com/linuxserver/docker-nomacs
screenshots: [RAW photo with metadata, Thumbnails]
keywords: [nomacs, image viewer, photos, raw, picture viewer]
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

# nomacs

nomacs is a free and open-source image viewer. It shows photos and RAW files quickly, with thumbnails, metadata, simple edits and side-by-side views. This app runs the desktop version of nomacs on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Fast viewing of JPG PNG TIFF and RAW
- Thumbnails and folder browsing
- Metadata and histogram
- Crop resize and simple adjustments
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7871 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open a folder of pictures in the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7871` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
