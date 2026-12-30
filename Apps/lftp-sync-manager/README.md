---
source: https://github.com/cj0r/lftp-sync-manager
screenshots: [Dashboard, File explorer, Live logs]
keywords: [lftp, SFTP, FTP, seedbox, sync, mirror, file transfer, rsync]
variables:
  - name: UMASK
    group: Files
    default: "002"
    description: >-
      The umask for new files.
  - name: ALLOW_REMOTE_WITHOUT_AUTH
    group: Security
    default: "false"
    description: >-
      true lets the page open from outside your home without a
      password. Only behind another sign-in.
---

# LFTP Sync Manager

LFTP Sync Manager runs lftp for you. Make profiles for your SFTP or FTP servers, then pull new files down from a seedbox or remote server, or push a local folder up, on a schedule or by hand. It shows live progress and filtered logs, can set up SSH keys for you, and has password and two-factor sign-in.

## Features

- Pull and push with lftp mirror over SFTP or FTP
- Schedules and manual runs
- Live progress and filtered logs
- SSH key setup from the web page
- Password and two-factor sign-in

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8710 and set a password under Settings, Web Security.
2. Add a profile with the host, port and login of your server.
3. Start a pull or push, or set a schedule.

## Before you install

Until you set a password, the web page only opens from your home network. Set one first. Pulled files are in /DATA/Downloads/LFTP. Files in /DATA/Uploads/LFTP are pushed. More settings are in the Variables tab; add them in the app settings.
