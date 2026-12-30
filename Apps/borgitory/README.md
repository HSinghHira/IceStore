---
source: https://github.com/mlapaglia/Borgitory
keywords: [backup, BorgBackup, Borg, rclone, archives, restore, Vorta, Borgmatic]
---

# Borgitory

Borgitory is a web interface for BorgBackup. Add local or SSH repositories, run backups with live progress, set schedules and pruning rules, list and restore archives, and copy repositories to the cloud with rclone. It sends notifications when jobs finish or fail.

## Features

- Local and SSH Borg repositories
- Live backup progress
- Schedules, pruning and checks
- List and restore archives
- Cloud sync with rclone
- Notifications

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8729 and make the first admin account.
2. Add a repository in /mnt/repos, or an SSH one.
3. Make a backup job for folders in /mnt/data.

## Before you install

Borgitory can read all of /DATA, which it sees as /mnt/data, so it can back up anything.
