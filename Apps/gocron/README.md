---
source: https://github.com/flohoss/gocron
screenshots: [Your jobs and their last runs, A job's log, The terminal, Jobs in light mode]
keywords: [cron, scheduler, jobs, automation, backups, restic, borg, rclone]
variables:
  - name: GC_LOG_LEVEL
    group: Server
    default: "info"
    description: >-
      How much to log: debug, info, warn or error.
  - name: GC_DELETE_RUNS_AFTER_DAYS
    group: Server
    default: "7"
    description: >-
      Days to keep run history. 0 keeps it forever.
  - name: GC_SERVER_TRUSTED_PROXIES
    group: Server
    default: ""
    description: >-
      Reverse proxy ranges (CIDRs), comma separated, whose X-Forwarded-For
      GoCron trusts.
  - name: GC_AUTH_OIDC_CLIENT_SECRET
    group: Sign in with OIDC
    default: ""
    description: >-
      Your OIDC client secret. Set the rest of auth.oidc in config.yaml.
---

# GoCron

GoCron is a small task scheduler. Write your jobs and their cron schedules in one YAML file, and GoCron runs them, retries failures, keeps their logs and lets you start any job by hand from a clean web page. It can install backup tools like restic, borg and rclone for you.

## Features

- Jobs, schedules and environment variables in one YAML file, reloaded live
- Standard cron schedules, timeouts, retries and pre and post commands
- Web page to see jobs, run them by hand and read their logs live
- A terminal in the web page, limited to commands you allow
- Health check callbacks when a job starts, ends or fails
- Optional restic, borgbackup, rclone and other tools, and OIDC sign-in

## How to use

1. Open GoCron from the your dashboard. You see the example jobs.
2. Open /DATA/AppData/gocron/config/config.yaml in the Files app and write your own jobs.
3. Save the file. GoCron picks up the changes by itself.
4. Click a job to run it now and read its log.

## Before you install

GoCron's jobs live in `/DATA/AppData/gocron/config/config.yaml`, made with examples on first start; edit it and GoCron reloads it by itself. The web page has no sign-in, so anyone on your network can run your jobs; keep it at home or turn on OIDC in the config. The first start takes a minute or two while it installs the tools listed in the config.
