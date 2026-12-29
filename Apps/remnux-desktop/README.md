---
site: https://remnux.org/
source: https://github.com/kasmtech/workspaces-images
screenshots: [Desktop]
keywords: [remnux, malware analysis, reverse engineering, forensics, security, linux desktop]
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

# REMnux Desktop

REMnux is a Linux toolkit for reverse-engineering and analysing malware. This app runs a REMnux desktop on your home server and shows it in a browser tab. Only open malware in a setup you trust to keep it away from your network.

## Features

- Malware analysis and reverse-engineering tools
- Document, script and network analysis
- Ubuntu 24.04 based
- Home folder kept between restarts
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8167 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Open a terminal or the menu and pick a tool.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8167` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `kasm_user` and the password is in the app's logs in the box marked CREDENTIALS. Files in the desktop's home folder are kept in /DATA/AppData/remnux-desktop/home.
