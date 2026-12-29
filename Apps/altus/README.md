---
site: https://github.com/amanharwara/altus
source: https://github.com/linuxserver/docker-altus
screenshots: [Chat, Settings, Themes]
keywords: [altus, whatsapp, messaging, chat, whatsapp web]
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

# Altus

Altus is a WhatsApp client with themes and support for several accounts, each in its own tab. This app runs the desktop version of Altus on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- WhatsApp Web in its own app
- Several accounts in tabs
- Themes and custom CSS
- Notifications and spell check
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7880 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Scan the QR code with WhatsApp on your phone to link the account.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7880` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
