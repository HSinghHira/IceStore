---
site: https://ultimaker.com/software/ultimaker-cura/
source: https://github.com/linuxserver/docker-cura
screenshots: [Prepare, Preview]
keywords: [cura, 3d printing, slicer, ultimaker, gcode, PrusaSlicer]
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

# UltiMaker Cura

UltiMaker Cura is free 3D printing software that slices 3D models into print files, with more than 400 settings and profiles for many printers. This app runs the desktop version of UltiMaker Cura on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Slices STL 3MF and OBJ models
- Profiles for hundreds of printers
- 400+ settings for fine-tuning
- Plugins from the Cura Marketplace
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7863 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add your printer, open a model from the home folder and save the sliced file.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7863` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
