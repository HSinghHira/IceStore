---
source: https://github.com/linuxserver/davos
screenshots: [Your schedules, A schedule with its server and local folders, Adding an FTP or SFTP host]
keywords: [ftp, sftp, seedbox, file transfer, automation, sync, downloads]
---

# davos

davos watches folders on your FTP, FTPS and SFTP servers, like a seedbox, and downloads new files to your home server on a schedule. Filters pick only the files you want, and it can delete them from the server afterwards and tell Sonarr, Radarr or Pushbullet when something arrives.

## Features

- FTP, FTPS and SFTP hosts
- Schedules from every minute to once a day
- Filters to fetch only the files you want
- Can delete files from the server once they are downloaded
- Notifications and webhooks when files arrive

## How to use

1. Open davos from the your dashboard.
2. In Settings, Hosts, add your FTP or SFTP server.
3. Make a schedule with the server folder to watch and /download as the local folder.

## Before you install

davos has no login. Files it fetches go to `/DATA/Downloads`.
