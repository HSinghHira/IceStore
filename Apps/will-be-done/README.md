---
source: https://github.com/will-be-done/will-be-done
keywords: [tasks, to-do, weekly planner, planner, offline]
screenshots: [Weekly timeline, Project board, Calendar week]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: WBD_EMAIL_PUBLIC_APP_URL
    group: Email
    default: ""
    description: >-
      Address used in emails, like http://[ZIMAOS-IP-
      ADDRESS]:7237.
  - name: WBD_EMAIL_FROM
    group: Email
    default: ""
    description: >-
      From address for emails.
  - name: WBD_EMAIL_RESEND_API_KEY
    group: Email
    default: ""
    description: >-
      Resend API key for sending emails.
  - name: WBD_CALENDAR_ALLOW_PRIVATE_NETWORKS
    group: Calendars
    default: "false"
    description: >-
      true allows calendar feeds on your home network.
  - name: WBD_BACKUP_ENABLED_TIERS
    group: Backups
    default: ""
    description: >-
      Which backup tiers to keep: hourly, daily, weekly,
      monthly.
  - name: WBD_CALENDAR_ENCRYPTION_KEY
    group: Advanced
    default: "(made for you)"
    description: >-
      Key that encrypts calendar links, at least 32
      characters. Blank means one is made and kept.
---

# Will Be Done

Will Be Done is a fast, private task planner built around a visual weekly timeline. Collect tasks, drag them onto the days of the week, and keep the few that matter right now in your Stash. The whole database lives in your browser too, so it opens instantly and works offline, then syncs with this server and the desktop apps when you are back online. It also has projects, a calendar view, mind maps, calendar sync and an HTTP API.

## Features

- Weekly timeline: one column per day
- Works offline, syncs when back online
- Projects, calendar view and mind maps
- Stash for the tasks in focus
- Vim-style keyboard control
- HTTP API with tokens

## How to use

1. Open the app and sign up.
2. Add tasks to the Inbox or straight onto a day.
3. Drag tasks between days to plan your week.

## Before you install


