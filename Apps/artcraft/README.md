---
site: https://getartcraft.com/
source: https://github.com/linuxserver/docker-craft-apps
screenshots: [PhotoCraft, VectorCraft, FilmCraft, LightCraft]
keywords: [artcraft, image editor, vector graphics, video editor, raw photos, design, photoshop]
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
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: LC_ALL
    group: Desktop
    default: ""
    description: >-
      The desktop language, like de_DE.UTF-8 or fr_FR.UTF-8.
---

# ArtCraft

ArtCraft is a suite of open-source creative apps written in Rust: PhotoCraft (image editor), VectorCraft (vector drawing), FilmCraft (video editor), LightCraft (photo library and raw developer), PdfCraft (PDF tools), EffectCraft (motion graphics), DesignCraft (page layout), FigCraft (interface design), TextureCraft (3D texture painting) and MaterialCraft (materials). This app runs them all in one desktop on your home server, shown in a browser tab.

## Features

- Image editing and vector drawing
- Video editing and motion graphics
- Photo library and raw developer
- PDF tools, page layout and interface design
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8172 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick an app from the desktop menu.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8172` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
