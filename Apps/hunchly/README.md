---
site: https://hunch.ly/
source: https://github.com/kasmtech/workspaces-images
keywords: [hunchly, osint, investigation, web capture, evidence, chrome]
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

# Hunchly

Hunchly saves every web page you visit while you research, with the date and a hash, so you have a record for an online investigation. This app is a Linux desktop with Google Chrome and the Hunchly extension, on your home server and shown in your browser tab.

## Features

- Captures each page you visit automatically
- Notes, tags and selectors for your case
- Search across everything you saw
- Chrome with the Hunchly extension ready
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8236 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Start a case in Hunchly and browse in Chrome.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the password. Open https://[ZIMAOS-IP-ADDRESS]:8236 and accept the browser's warning about the self-signed certificate. Plain http does not work. Sign in as kasm_user with that password.
