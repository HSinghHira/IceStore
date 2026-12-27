---
site: https://www.crashplan.com/
source: https://github.com/jlesage/docker-crashplan-pro
keywords: [crashplan, backup, cloud backup, code42, file versions, restore]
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

# CrashPlan PRO

CrashPlan PRO (CrashPlan for Small Business) backs up your files to the CrashPlan cloud, keeps every version and lets you restore them later. This app runs the CrashPlan desktop client on your home server and shows it in a browser tab, so your /DATA folder is backed up all the time.

## Features

- Continuous backup to the CrashPlan cloud
- Keeps file versions and deleted files
- Pick the folders under /storage to back up
- Restore files from any date
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8232 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Sign in to your CrashPlan account and pick folders under /storage.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8232 and accept the browser's warning about the self-signed certificate. Plain http does not work.
