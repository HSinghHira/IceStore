---
site: https://bambulab.com/en/download/studio
source: https://github.com/linuxserver/docker-bambustudio
screenshots: [Slicer]
keywords: [bambu studio, 3d printing, slicer, bambu lab, gcode, Cura, PrusaSlicer]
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

# Bambu Studio

Bambu Studio is Bambu Lab's open-source slicer. It turns 3D models into print files, with project-based workflows, tuned slicing and remote control of Bambu printers. This app runs the desktop version of Bambu Studio on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Slices STL 3MF STEP and OBJ models
- Project files with several plates
- Ready-made printer and filament profiles
- Sends prints to Bambu Lab printers on your network
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7861 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open a 3D model from the home folder and slice it for your printer.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7861` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
