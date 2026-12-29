---
site: https://www.darktable.org/
source: https://github.com/linuxserver/docker-darktable
screenshots: [Lighttable]
keywords: [darktable, raw, photo editor, lightroom alternative, photography]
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

# darktable

darktable is a free and open-source photography app and raw developer, a virtual lighttable and darkroom for your photos. This app runs the desktop version of darktable on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Develops raw files from most cameras
- Non-destructive edits with many modules
- Tags, ratings and collections for your photo library
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7681 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use darktable in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7681` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
