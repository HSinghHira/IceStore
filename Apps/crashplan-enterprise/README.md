---
site: https://www.crashplan.com/
source: https://github.com/jlesage/docker-crashplan-enterprise
keywords: [crashplan, code42, enterprise backup, backup, restore, file versions]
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
      The password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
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

# CrashPlan Enterprise

CrashPlan Enterprise (once Code42) is the backup client for companies that run CrashPlan for their staff. This app runs the desktop client on your home server and shows it in a browser tab, so it backs up your /DATA folder to your organisation's CrashPlan servers.

## Features

- Backs up to your organisation's CrashPlan
- Keeps file versions and deleted files
- Pick the folders under /storage to back up
- Restore files from any date
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8233 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Enter your organisation's CrashPlan server and account.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8233 and accept the browser's warning about the self-signed certificate. Plain http does not work.
