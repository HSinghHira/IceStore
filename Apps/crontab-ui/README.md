---
site: https://github.com/alseambusher/crontab-ui
source: https://github.com/alseambusher/crontab-ui
screenshots: [Cron jobs, Backups, Import from crontab]
keywords: [crontab ui, cron, scheduler, jobs, automation, linux]
---

# Crontab UI

Crontab UI is a simple web page for cron jobs. Add, edit, pause and delete jobs, see their logs, and back up or import your crontab. Here it runs its own cron inside the container.

## Features

- Add, edit and pause cron jobs
- Logs for each job
- Backups and import
- Mail on job errors
- Basic login

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8307.
2. Add a job with its schedule and command.
3. Press Save to crontab.

## Before you install

Set BASIC_AUTH_USER and BASIC_AUTH_PWD in the app settings, because the page can run commands and is open at first. Open http://[ZIMAOS-IP-ADDRESS]:8307 after installing.
