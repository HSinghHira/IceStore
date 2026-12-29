---
site: https://www.libreoffice.org/
source: https://github.com/linuxserver/docker-libreoffice
screenshots: [Writer, Calc, Impress]
keywords: [libreoffice, office, documents, spreadsheet, word processor, presentation]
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

# LibreOffice

LibreOffice is a free office suite with Writer for documents, Calc for spreadsheets, Impress for slides, Draw and Base, and it opens Microsoft Office files. This app runs the desktop version of LibreOffice on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Writer, Calc, Impress, Draw and Base
- Opens and saves Word, Excel and PowerPoint files
- Edit files that are already on your ZimaOS storage
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7676 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Use LibreOffice in the browser tab.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7676` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
