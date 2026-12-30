---
source: https://github.com/karanhudia/borg-ui
screenshots: [Dashboard, Repositories, Backups, Archive browser]
keywords: [backup, BorgBackup, Borg, archives, restore, Vorta, Borgmatic, deduplication]
variables:
  - name: INITIAL_ADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      The first admin password. Made on first start when empty.
---

# Borg UI

Borg UI is a modern web interface for BorgBackup. Add local, SSH or SFTP repositories, run backups with live progress, browse and restore files from any archive, and set up schedules, pruning, checks and hooks. A dashboard shows the health, activity and size of every repository.

## Features

- Dashboard for repository health, activity and storage
- Local, SSH and SFTP repositories
- Live backup progress, archive browsing and restore
- Schedules, prune, compact and check jobs
- Pre and post backup hooks and notifications

## How to use

1. Open the app log and find the CREDENTIALS box with the admin password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8695 and sign in as admin.
3. Add a repository, pick folders under /local and run your first backup.

## Before you install

Borg UI makes the first admin password on its first start. It is in the CREDENTIALS box in the app log. Borg UI can read and write everything in /DATA, which it sees as /local. More settings are in the Variables tab; add them in the app settings.
