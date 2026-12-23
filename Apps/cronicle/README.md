---
site: https://cronicle.net
source: https://github.com/jhuckaby/Cronicle
screenshots: [Schedule, Home]
keywords: [cron, scheduler, jobs, tasks, automation, Jenkins, Rundeck, crontab]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CRONICLE_base_app_url
    group: Web
    default: "http://localhost:3012"
    description: >-
      The address you open Cronicle at, used in emails and links.
  - name: CRONICLE_smtp_hostname
    group: Email
    default: "localhost"
    description: >-
      Your mail server, for job emails. Set CRONICLE_smtp_port and
      CRONICLE_email_from too.
  - name: CRONICLE_email_from
    group: Email
    default: "admin@cronicle.com"
    description: >-
      The sender address of job emails.
  - name: CRONICLE_job_memory_max
    group: Jobs
    default: "1073741824"
    description: >-
      The most memory a job may use, in bytes.
---

# Cronicle

Cronicle is a task scheduler with a web interface. Schedule shell scripts and HTTP requests like cron jobs, watch them run live, see their history and stats, and get alerts when they fail.

## Features

- Schedule jobs by minute, hour, day, weekday or month
- Shell script, HTTP request and custom plugins
- Live job log and progress in the browser
- Job history, stats and performance graphs
- Time zones, catch-up runs and queues
- Retries, timeouts and chained events
- Email and web hook alerts
- Users with roles and API keys

## How to use

1. Open the app log and find the CREDENTIALS box.
2. Sign in with that user and password.
3. Open Schedule and press Add Event to make your first job.

## Before you install

Cronicle's default admin password is replaced with one made for your install. Find it in the CREDENTIALS box in the app log.
