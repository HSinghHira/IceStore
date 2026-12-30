---
source: https://notes.futo.tech/
keywords: [notes, sync, encrypted, FUTO, end-to-end, private, Standard Notes, Joplin]
---

# FUTO Notes Server

This is the sync server for FUTO Notes, the note app for phones and computers. Notes are encrypted on your device before they are sent, so the server only ever keeps scrambled data it cannot read. Point the FUTO Notes app at it and your notes sync between your devices without a cloud account.

## Features

- Sync for the FUTO Notes apps
- Notes encrypted on your devices
- One sync password
- SQLite and files, no extra database
- Small and quick
- No cloud account

## How to use

1. Open the app log and find the CREDENTIALS box with the sync password.
2. In the FUTO Notes app, add a sync server at http://[ZIMAOS-IP-ADDRESS]:8738.
3. Enter the sync password and your notes start syncing.

## Before you install

The sync password is made on the first start. It is in the CREDENTIALS box in the app log. Set FUTO_NOTES_PASSWORD in the app settings to choose your own.
