---
site: https://calligra.org/
source: https://github.com/linuxserver/docker-calligra
keywords: [calligra, office suite, word processor, spreadsheet, presentation, kde, Microsoft Office]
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

# Calligra

Calligra is KDE's office and graphic art suite, with Words for documents, Sheets for spreadsheets, Stage for presentations and Karbon for vector drawing. This app runs the desktop version of Calligra on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Words for letters and documents
- Sheets for spreadsheets and charts
- Stage for slide shows
- Karbon for vector drawings
- Opens OpenDocument files
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7862 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Pick Words, Sheets or Stage and save your files in the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7862` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
