---
site: https://rsnapshot.org/
source: https://github.com/linuxserver/docker-rsnapshot
keywords: [backup, snapshots, rsync, hard links, time machine, incremental backup, restore]
---

# rsnapshot

rsnapshot makes snapshots of your folders with rsync and hard links. Every snapshot looks like a full copy you can browse, but files that did not change take no extra space. Keep as many hourly, daily, weekly and monthly snapshots as you like. Your ZimaOS /DATA folder is in the app, read-only, and snapshots go to /DATA/AppData/rsnapshot/snapshots. A small status page from IceStore shows whether it runs, what is left to set up and the end of its log.

## Features

- Snapshots you can browse like normal folders
- Unchanged files take no extra space
- Keep hourly, daily, weekly and monthly copies
- Back up over SSH from other computers too
- Status page with the snapshots and the log

## How to use

1. Install the app. It makes rsnapshot.conf and a schedule file on first start.
2. In /DATA/AppData/rsnapshot/config/rsnapshot.conf, change the backup line to the folders to keep, like /data/Documents/.
3. In crontabs/root next to it, remove the # in front of the rsnapshot alpha and rsnapshot beta lines.
4. Restart the app. Open it to see each snapshot.

## Before you install

No backups run until you turn on a schedule in /DATA/AppData/rsnapshot/config/crontabs/root. By default it backs up all of /DATA. Change the backup lines in rsnapshot.conf to the folders you need. Snapshots on the same disk do not protect you from a broken disk. Map /.snapshots to another disk for that.
