---
site: https://www.solidtime.io
source: https://github.com/solidtime-io/solidtime
screenshots: [Dashboard]
keywords: [time tracking, timesheets, billable hours, freelancers, projects, reports, Toggl, Clockify, Harvest]
services:
  - { name: solidtime, path: /, icon: globe }
variables:
  - name: APP_ENABLE_REGISTRATION
    group: Sign-up and accounts
    default: "off"
    description: >-
      Who can make an account. on lets anyone sign up, invite-only lets
      only invited people join, off allows no new accounts (admins make
      them).
  - name: SUPER_ADMINS
    group: Sign-up and accounts
    default: ""
    description: >-
      Emails of super admins, separated by commas. Leave it out to make
      only ADMIN_EMAIL a super admin.
  - name: ADMIN_NAME
    group: Sign-up and accounts
    default: "Admin"
    description: >-
      Name of the first admin, used only on the first start.
  - name: MAIL_HOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your SMTP server. Until it is set, emails (invites, password resets)
      are only written to the log.
  - name: MAIL_PORT
    group: Email (SMTP)
    default: "2525"
    description: >-
      SMTP port, like 587 or 465.
  - name: MAIL_USERNAME
    group: Email (SMTP)
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email (SMTP)
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_SCHEME
    group: Email (SMTP)
    default: ""
    description: >-
      Set to smtps for port 465. Leave it out for STARTTLS or no encryption.
  - name: MAIL_FROM_ADDRESS
    group: Email (SMTP)
    default: "no-reply@solidtime.local"
    description: >-
      The address emails come from.
  - name: MAIL_FROM_NAME
    group: Email (SMTP)
    default: "solidtime"
    description: >-
      The name emails come from.
  - name: GOTENBERG_URL
    group: Features
    default: ""
    description: >-
      Address of a Gotenberg server, like http://192.168.1.20:3000, for PDF
      reports and invoices. Leave it out to keep PDF export off.
  - name: APP_FORCE_HTTPS
    group: Server
    default: "false"
    description: >-
      Set to true when you open solidtime over https through a reverse
      proxy.
  - name: SESSION_LIFETIME
    group: Server
    default: "120"
    description: >-
      Minutes you stay signed in without using the app.
  - name: LOG_LEVEL
    group: Logs
    default: "warning"
    description: >-
      How much the app logs: debug, info, warning or error.
---

# solidtime

solidtime is an open-source time tracker for freelancers and agencies. Start a timer or add time by hand, sort it by project, task and client, set billable rates and see where the hours went in reports. PostgreSQL, the scheduler and the queue worker run inside this one container.

## Features

- Timer and manual time entries with projects, tasks, clients and tags
- Billable rates per organization, project or member
- Reports and dashboards, with CSV export
- Several organizations and teams with roles
- Import from Toggl, Clockify and other trackers
- Browser extension and desktop app connect to your own server

## How to use

1. Open the app's log and find the box marked CREDENTIALS.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7616` and sign in with the email and password from that box.
3. Change the password in your profile, then start a timer.

## Before you install

Set `ADMIN_EMAIL` to your email: the first start makes that account with a random password and shows both in the app's log, in the box marked CREDENTIALS. Change `localhost` in `PUBLIC_URL` to your ZimaOS IP (`http://[ZIMAOS-IP-ADDRESS]:7616`) or your own https address, so links in emails work. Sign-up is off until you set `APP_ENABLE_REGISTRATION`; emails go only to the log until you set an SMTP server. PDF reports need a Gotenberg server (`GOTENBERG_URL`), which is not bundled. The first start takes two or three minutes.
