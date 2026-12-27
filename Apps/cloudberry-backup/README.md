---
site: https://www.msp360.com/backup/linux/
source: https://github.com/jlesage/docker-cloudberry-backup
keywords: [cloudberry, msp360, backup, s3 backup, backblaze, wasabi, encryption]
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

# MSP360 Backup (CloudBerry)

MSP360 Backup, once called CloudBerry Backup, copies your files to the storage you pick: Amazon S3, Backblaze B2, Wasabi, Azure, Google Cloud, a network share and more. It can compress and encrypt the backups and keeps old versions. This app runs the Linux edition on your home server and shows it in a browser tab.

## Features

- Backs up to S3, B2, Wasabi, Azure, Google Cloud and more
- Encryption and compression
- Schedules and retention rules
- Restore any version of a file
- Login made for you on first start

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open https://[ZIMAOS-IP-ADDRESS]:8234 and accept the certificate warning.
3. Sign in with the username and password from the CREDENTIALS box.
4. Add a storage account and a backup plan for folders under /storage.

## Before you install

Open the app's logs and find the box marked CREDENTIALS with the username and password. Open https://[ZIMAOS-IP-ADDRESS]:8234 and accept the browser's warning about the self-signed certificate. Plain http does not work.
