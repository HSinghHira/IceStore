---
site: https://github.com/junkerderprovinz/arrowloop
source: https://github.com/junkerderprovinz/arrowloop
screenshots: [Sync jobs, Preview before a run]
keywords: [file sync, two-way sync, backup, rclone, Syncthing, FreeFileSync, cloud drive, folders]
---

# ArrowLoop

ArrowLoop keeps two folders in step, in one direction or both. A folder on your server can sync with a cloud drive, another server or your desktop and Android apps. Before a run it lists every change for you to check, asks when both sides changed a file, keeps deleted files in a trash, and stops a run that would delete more than half of the known files.

## Features

- One-way and two-way sync jobs on a schedule
- A preview of every change before anything moves
- Conflict choices when both sides changed a file
- Trash, history and a stop for runs that would delete too much
- Cloud drives, SFTP, WebDAV, S3 and other servers
- Desktop and Android apps that pair through a sealed relay

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8613 in your browser.
2. Set a password in Settings.
3. Click Add a job and pick a folder in /data and where it should sync.
4. Check the preview and press Run.

## Before you install

ArrowLoop opens without a password until you set one in Settings. Set one right after you install. Your /DATA folder appears as /data inside ArrowLoop.
