---
site: https://pretalx.com
source: https://github.com/pretalx/pretalx
keywords: [conference, call for papers, CfP, schedule, speakers, events, review, Sessionize]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PRETALX_INIT_ORGANISER_NAME
    group: First start
    default: "My organiser"
    description: >-
      Name of the organiser made on the first start.
  - name: PRETALX_INIT_ORGANISER_SLUG
    group: First start
    default: "organiser"
    description: >-
      Short web name of that organiser.
  - name: PRETALX_LANGUAGE_CODE
    group: Server
    default: "en"
    description: >-
      Default language.
  - name: PRETALX_FILE_UPLOAD_LIMIT
    group: Server
    default: "10"
    description: >-
      Largest upload in MB.
  - name: GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      How many web workers run at once.
  - name: PRETALX_MAIL_FROM
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: PRETALX_MAIL_HOST
    group: Email
    default: "localhost"
    description: >-
      SMTP server for emails.
  - name: PRETALX_MAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: PRETALX_MAIL_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: PRETALX_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: PRETALX_MAIL_TLS
    group: Email
    default: "False"
    description: >-
      Set to True for STARTTLS.
  - name: PRETALX_MAIL_SSL
    group: Email
    default: "False"
    description: >-
      Set to True for SMTP over SSL.
---

# pretalx

pretalx runs the speaker side of a conference or meetup. Open a call for papers, let speakers send in their talks, review and rate them with your team, then build the schedule with drag and drop and publish it on your own site. PostgreSQL, Redis, the web server and the task worker all run inside this one app.

## Features

- Call for papers with your own questions and tracks
- Review with scores and teams
- Drag-and-drop schedule editor
- Public schedule, speaker pages and feeds
- Emails to speakers with templates
- Plugins, a REST API and many languages

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Sign in at /orga/ with the email and password from the app log.
3. Make your first event and open the call for papers.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7809`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. The admin email and password are in the CREDENTIALS box in the app log.
