---
site: https://selkies-project.github.io/sealskin/
source: https://github.com/linuxserver/docker-sealskin
keywords: [browser isolation, remote browser, app streaming, kasm, selkies, security, sandbox]
variables:
  - name: HOST_URL
    group: Setup
    default: ""
    description: >-
      Your server address or domain. Set it before the first start to have
      it written into admin.json for you.
  - name: SEALSKIN_SESSION_ISOLATION
    group: Sessions
    default: "false"
    description: >-
      Set to true to run each session on its own Docker network.
  - name: SEALSKIN_NODE_NAME
    group: Sessions
    default: ""
    description: >-
      The server name, if the container is not called sealskin.
---

# SealSkin

SealSkin is a self-hosted browser isolation and app streaming platform. It starts browsers and desktop apps in their own containers on your server and streams them to a browser tab, the browser extension or the phone apps. Open a strange link or file in a throwaway browser, or give people apps without installing anything on their devices.

## Features

- Open links and files in throwaway browsers
- An app store of desktop apps to stream
- Users, groups and limits
- Browser extension for Chrome and Firefox, and iOS and Android apps

## How to use

1. Install the app, then open /DATA/AppData/sealskin/config in the Files app.
2. For the web app, open https://[ZIMAOS-IP-ADDRESS]:8534 and paste the key from the file root_key.
3. For the Chrome extension, open admin.json, replace HOST_URL in it with your server address, and import it.
4. Copy both files somewhere safe and delete them from the server.

## Before you install

Your admin keys are in /DATA/AppData/sealskin/config: root_key for the web app and admin.json for the extension and phone apps. SealSkin starts other containers through Docker, so it has full control of Docker on this server. With the built-in self-signed certificate only the Chrome extension works. The web app, Firefox and phone apps need a trusted certificate from a reverse proxy.
