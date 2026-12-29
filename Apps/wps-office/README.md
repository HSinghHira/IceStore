---
site: https://www.wps.com/
source: https://github.com/linuxserver/docker-wps-office
screenshots: [Writer, Spreadsheets]
keywords: [wps office, office suite, word processor, spreadsheet, presentation, Microsoft Office]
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

# WPS Office

WPS Office is an office suite for documents, spreadsheets, presentations and PDFs that opens and saves Microsoft Office files. This app runs the desktop version of WPS Office on your home server and shows it in a browser tab, so you can use it from any computer or tablet.

## Features

- Writer for documents
- Spreadsheets with formulas and charts
- Presentation for slides
- Works with Word Excel and PowerPoint files
- Runs in a browser tab, on any computer or tablet
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:7876 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Open or make a file and save it in the home folder.

## Before you install

Open `https://[ZIMAOS-IP-ADDRESS]:7876` (https, not http) and accept the browser's warning about the self-signed certificate. The username is `zima` and the password is in the app's logs in the box marked CREDENTIALS.
