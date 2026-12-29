---
site: https://ardour.org/
source: https://github.com/linuxserver/docker-ardour
screenshots: [Editor, Mixer]
keywords: [ardour, audio, recording, daw, music production, mixing, Pro Tools]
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

# Ardour

Ardour is a free and open-source digital audio workstation for recording, editing and mixing music, podcasts and film sound. This app runs the desktop version of Ardour on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Unlimited audio and MIDI tracks
- Non-destructive editing with clips and regions
- Mixer with plugins and automation
- Export to WAV FLAC MP3 and more
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7860 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Make a new session and save it in the home folder so it stays on your server.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7860` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
