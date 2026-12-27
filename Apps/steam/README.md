---
site: https://store.steampowered.com/
source: https://github.com/kasmtech/workspaces-images
keywords: [steam, games, game launcher, valve, pc games, gaming]
variables:
  - name: VNC_PW
    group: Login
    default: ""
    description: >-
      The password for the user kasm_user. Leave it out to use the one
      made on first start, shown in the CREDENTIALS box.
  - name: VNC_RESOLUTION
    group: Desktop
    default: "1280x720"
    description: >-
      The starting size of the desktop, like 1920x1080. The browser tab
      can resize it.
  - name: MAX_FRAME_RATE
    group: Desktop
    default: "24"
    description: >-
      The highest number of frames per second sent to the browser.
  - name: APP_ARGS
    group: Desktop
    default: ""
    description: >-
      Extra command-line options for the app that starts with the
      desktop.
---

# Steam

Steam is Valve's store and launcher for PC games. This app runs the Steam client inside a Linux desktop on your home server and shows it in your browser tab, so you can browse your library, download games and run simple ones. Fast 3D games need a graphics card, which this desktop does not use.

## Features

- The full Steam client
- Download and manage your game library
- Steam store, friends and chat
- Runs in a browser tab
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8235 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Sign in to Steam in the window that opens.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the password. Open https://[ZIMAOS-IP-ADDRESS]:8235 and accept the browser's warning about the self-signed certificate. Plain http does not work. Sign in as kasm_user with that password.
