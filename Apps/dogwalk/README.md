---
site: https://studio.blender.org/projects/dogwalk/
source: https://github.com/linuxserver/docker-dogwalk
screenshots: [Walking in the winter woods]
keywords: [dogwalk, game, blender studio, indie game, games]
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

# DOGWALK

DOGWALK is a short, free game made by Blender Studio. You play a big, friendly dog and explore snowy winter woods with a little kid. This app runs the game on your home server and shows it in a browser tab, so you can play it from any computer or tablet.

## Features

- A short story game about a dog and a kid in the snow
- Made by Blender Studio, free and open
- Keyboard and controller play
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8508 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Start DOGWALK from the desktop and play.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8508` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
