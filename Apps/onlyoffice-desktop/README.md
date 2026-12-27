---
site: https://www.onlyoffice.com/desktop.aspx
source: https://github.com/kasmtech/workspaces-images
keywords: [onlyoffice, office suite, word, excel, powerpoint, documents, spreadsheets]
variables:
  - name: VNC_PW
    group: Login
    default: ""
    description: >-
      The password for the user kasm_user. Leave it out to use the one
      made on first start, shown in the CREDENTIALS box.
  - name: VNC_RESOLUTION
    group: Desktop
    default: "1280x720"
    description: >-
      The starting size of the desktop, like 1920x1080. The browser tab
      can resize it.
  - name: MAX_FRAME_RATE
    group: Desktop
    default: "24"
    description: >-
      The highest number of frames per second sent to the browser.
  - name: APP_ARGS
    group: Desktop
    default: ""
    description: >-
      Extra command-line options for the app that starts with the
      desktop.
---

# ONLYOFFICE Desktop Editors

ONLYOFFICE Desktop Editors open and edit Word, Excel and PowerPoint files with the look of a modern office suite, and also fill in PDF forms. This app runs the desktop editors in a Linux desktop on your home server and shows them in your browser tab. It needs no document server.

## Features

- Edit DOCX, XLSX and PPTX files
- Fill in and edit PDF forms
- Tabs for many open files
- Works without a document server
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8237 and accept the certificate warning.
3. Sign in as kasm_user with the password from the CREDENTIALS box.
4. Open or make a document in the editors.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the password. Open https://[ZIMAOS-IP-ADDRESS]:8237 and accept the browser's warning about the self-signed certificate. Plain http does not work. Sign in as kasm_user with that password.
