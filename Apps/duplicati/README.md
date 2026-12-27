---
site: https://duplicati.com
source: https://github.com/duplicati/duplicati
keywords: [backup, encryption, cloud backup, s3, backblaze, restic, borg]
variables:
  - name: DUPLICATI__WEBSERVICE_PASSWORD
    group: Login
    default: ""
    description: >-
      The web password. Leave it out to use the one made on first start,
      shown in the CREDENTIALS box.
  - name: SETTINGS_ENCRYPTION_KEY
    group: Login
    default: ""
    description: >-
      The key that encrypts Duplicati's saved settings. Leave it out to
      use the one made on first start. Don't change it later.
---

# Duplicati

Duplicati backs up the folders on your home server to cloud storage, another NAS or an external disk. Backups are encrypted before they leave, compressed and split into blocks so each new run only sends what changed, and you can restore single files from any point in time.

## Features

- Backs up to S3, Backblaze B2, Google Drive, OneDrive, Dropbox, SFTP, WebDAV and more
- AES-256 encryption before anything leaves the server
- Only changed blocks are sent on each run
- Schedules, retention rules and email reports
- Restore single files or whole folders from any version

## How to use

1. Open the app's logs in ZimaOS and find the box marked CREDENTIALS.
2. Open Duplicati from the your dashboard and sign in with that password.
3. Click Add backup, choose where to send it and set a backup passphrase.
4. Pick the folders to back up under /source and set a schedule.

## Before you install

Duplicati makes its web password on first start: open the app's logs and find the box marked CREDENTIALS. It also makes a key that encrypts its saved settings; both are in `/DATA/AppData/duplicati/config/.icestore-secrets.env`, so keep that file.
