---
site: https://jdownloader.org/
source: https://github.com/jlesage/docker-jdownloader-2
keywords: [jdownloader, download manager, downloads, file hosters, youtube, links]
variables:
  - name: WEB_AUTHENTICATION_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username for the web GUI.
  - name: WEB_AUTHENTICATION_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first
      start, shown in the CREDENTIALS box.
  - name: DARK_MODE
    group: Desktop
    default: "0"
    description: >-
      Set to 1 for dark mode.
  - name: DISPLAY_WIDTH
    group: Desktop
    default: "1920"
    description: >-
      Width of the desktop in pixels.
  - name: DISPLAY_HEIGHT
    group: Desktop
    default: "1080"
    description: >-
      Height of the desktop in pixels.
  - name: KEEP_APP_RUNNING
    group: Desktop
    default: "0"
    description: >-
      Set to 1 to start the app again if it closes.
---

# JDownloader 2

JDownloader 2 is a free download manager for links from file hosters, video sites and more. It splits and resumes downloads, solves many captchas, unpacks archives and can be controlled from My.JDownloader. This app runs it on your home server and shows it in a browser tab.

## Features

- Downloads from hundreds of file hosters and sites
- Pause resume and parallel downloads
- Unpacks archives when done
- Link grabber for whole pages
- Remote control through My.JDownloader
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8100 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Paste links into the LinkGrabber and start the downloads. Finished files land in /DATA/Downloads.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8100 and accept the browser's warning about the self-signed certificate. Plain http does not work.
