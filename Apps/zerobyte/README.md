---
site: https://github.com/nicotsx/zerobyte
source: https://github.com/nicotsx/zerobyte
screenshots: [Backup jobs, Sources, Repository, Restore]
keywords: [zerobyte, backup, restic, rclone, snapshots, s3 backup]
---

# Zerobyte

Zerobyte schedules and runs your backups with restic from a clean web page. Add the folders to protect and the places to store backups, such as a local disk, S3, Backblaze or any rclone remote, then set a schedule and how many snapshots to keep.

## Features

- restic backups with schedules
- Local, S3, B2, SFTP and rclone repositories
- Retention rules for snapshots
- Browse and restore snapshots
- Notifications when a backup fails

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8250 and make your account.
2. Add a volume: a folder under /storage to back up.
3. Add a repository and a backup job with a schedule.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8250 right after installing and make your account, because the first person to open it does that. Your /DATA folder is shared with the app as /storage.
