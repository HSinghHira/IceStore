---
site: https://databasus.com
source: https://github.com/databasus/databasus
screenshots: [Backups and health checks]
keywords: [database backup, PostgreSQL, MySQL, MongoDB, pg_dump, S3, backups, Postgresus]
---

# Databasus

Databasus backs up your databases on a schedule and keeps the copies where you want them: a local folder, S3, Google Drive, Dropbox, FTP, SFTP or Cloudflare R2. It works best with PostgreSQL and also handles MySQL, MariaDB and MongoDB. Health checks show when a database is down, and Slack, Discord, Telegram or email tell you how each backup went.

## Features

- Scheduled backups of PostgreSQL, MySQL, MariaDB and MongoDB
- Storage on local disk, S3, R2, Google Drive, Dropbox, FTP and SFTP
- Encrypted and compressed backups with retention rules
- Health checks for each database
- Notifications on Slack, Discord, Telegram, Teams and email
- Workspaces with viewer, member, admin and owner roles

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8618 in your browser.
2. Sign up. The first account runs the instance.
3. Download the master key when asked and keep it safe.
4. Click New Database and follow the wizard.

## Before you install

Keep the master key somewhere safe. Without it no backup can be restored. A copy is in /DATA/AppData/databasus/data/secret.key. For a database on this ZimaOS use its IP address in place of localhost.
