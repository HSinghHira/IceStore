---
site: https://ferdium.org/
source: https://github.com/linuxserver/docker-ferdium
screenshots: [Workspaces, Services]
keywords: [ferdium, messaging, all-in-one messenger, slack, whatsapp, Franz, Rambox]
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

# Ferdium

Ferdium combines your messaging and web apps, like WhatsApp, Slack, Telegram, Discord and Gmail, into one app with a tab for each. This app runs the desktop version of Ferdium on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Hundreds of ready-made services
- Several accounts of the same service
- Workspaces to group services
- Do not disturb and notification settings
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7866 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add the services you use and sign in to each one.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7866` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
