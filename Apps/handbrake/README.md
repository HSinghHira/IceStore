---
site: https://handbrake.fr/
source: https://github.com/linuxserver/docker-handbrake
keywords: [handbrake, video converter, transcoding, encoder, h264, h265, av1]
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

# HandBrake

HandBrake is a free tool for converting video from nearly any format to modern, widely supported codecs like H.264, H.265 and AV1. This app runs the desktop version of HandBrake on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Converts nearly any video format
- Ready-made presets for devices
- Queue for many files
- Subtitles chapters and audio tracks
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7895 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open a video from the home folder, pick a preset and start the queue.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7895` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
