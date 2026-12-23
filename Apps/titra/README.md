---
site: https://titra.io
source: https://github.com/titraio/titra
screenshots: [Project overview, Track time]
keywords: [time tracking, timesheet, projects, hours, freelance, Toggl, Clockify, Harvest]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MAIL_URL
    group: Email
    default: ""
    description: >-
      Your mail server as smtp://user:password@host:port, for password
      reset emails.
  - name: METEOR_SETTINGS
    group: Advanced
    default: ""
    description: >-
      Meteor settings as JSON.
---

# titra

titra is a time tracking app for freelancers and small teams. Log hours on projects and tasks with a stopwatch or by hand, see where the time went in charts and reports, and export it for invoices.

## Features

- Track time by day, week or month, or with a stopwatch
- Projects, tasks and customers
- Charts and reports of where time went
- Share projects with your team
- Export to CSV and Excel
- Wekan, Zammad and Gitlab imports, plus an API

## How to use

1. Open titra and click Register.
2. Make your account. The first account becomes the admin.
3. Track time on the project made for you, or add your own.

## Before you install

Make your account right after the install: the first account becomes the admin. titra and MongoDB 8 run in one container; MongoDB 8 needs a CPU with AVX.
