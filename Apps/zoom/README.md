---
site: https://zoom.us/
source: https://github.com/kasmtech/workspaces-images
keywords: [zoom, video meetings, video calls, conferencing, webinar, meetings]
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

# Zoom

Zoom is a video meeting app. This app runs the Zoom desktop client on your home server inside a Linux desktop in your browser tab, so you can join meetings from a computer that cannot install Zoom.

## Features

- Join and host video meetings
- Screen sharing and chat
- No install on the computer you use
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8146 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Join a meeting with its ID or sign in. Allow the browser to use your microphone if asked.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:8146` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `kasm_user` and the password is in the app's logs in the box marked CREDENTIALS. Files in the desktop's home folder are kept in /DATA/AppData/zoom/home.
