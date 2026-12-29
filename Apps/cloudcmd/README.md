---
site: https://cloudcmd.io/
source: https://github.com/coderaiser/cloudcmd
screenshots: [File panels, Console, Editor]
keywords: [cloud commander, file manager, files, web file manager, two panels, console, editor]
variables:
  - name: CLOUDCMD_PASSWORD
    group: Login
    default: ""
    description: >-
      The password. Leave it out to use the one made on first
      start.
  - name: CLOUDCMD_USERNAME
    group: Login
    default: "zima"
    description: >-
      The username.
  - name: CLOUDCMD_CONSOLE
    group: Features
    default: "true"
    description: >-
      Set to false to turn off the web console.
  - name: CLOUDCMD_TERMINAL
    group: Features
    default: "false"
    description: >-
      Set to true for the terminal (needs gritty).
  - name: CLOUDCMD_ONE_FILE_PANEL
    group: Features
    default: "false"
    description: >-
      Set to true to show one panel.
---

# Cloud Commander

Cloud Commander is a web file manager with two panels, like Norton or Total Commander. Copy, move, rename and pack files, view pictures and videos, edit text with a built-in editor and run commands in a web console.

## Features

- Two panels with keyboard shortcuts
- Copy move rename and pack files
- Built-in text editor
- Picture and video viewer
- Web console

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open http://[ZIMAOS-IP-ADDRESS]:8112 and sign in as zima.
3. Your /DATA folder is shown in the panels.

## Before you install

The username is zima and the password is in the CREDENTIALS box in the app's logs. It shows and can change everything in /DATA, and its console runs commands, so keep the login to yourself.
