---
site: https://claper.co
source: https://github.com/ClaperCo/Claper
screenshots: [Presenter and audience views]
keywords: [presentation, audience interaction, live polls, q and a, quiz, slides, Slido, Mentimeter, Kahoot]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ENABLE_ACCOUNT_CREATION
    group: Accounts
    default: "true"
    description: >-
      Set false to stop new registrations.
  - name: EMAIL_CONFIRMATION
    group: Accounts
    default: "false"
    description: >-
      Ask new accounts to confirm their email. Needs a mail server.
  - name: MAIL_TRANSPORT
    group: Email
    default: "local"
    description: >-
      smtp to send emails, local to keep them.
  - name: MAIL_FROM
    group: Email
    default: "noreply@claper.co"
    description: >-
      Sender of Claper's emails.
  - name: SMTP_RELAY
    group: Email
    default: ""
    description: >-
      Mail server.
  - name: SMTP_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: MAX_FILE_SIZE_MB
    group: Uploads
    default: "15"
    description: >-
      Largest slide file, in MB.
---

# Claper

Claper turns your presentations into a conversation. Upload your slides, and the audience joins from their phones with a code to send questions and reactions, answer polls, quizzes and forms, while you see it all live. PostgreSQL runs inside the app.

## Features

- Upload PDF or PowerPoint slides
- Live polls, quizzes, forms and word clouds
- Questions and reactions from the audience
- Presenter view and moderation
- Reports after the event

## How to use

1. Open Claper from the your dashboard.
2. Register an account, then create an event and upload your slides.
3. Share the event code. The audience joins at your Claper address.

## Before you install

`BASE_URL` must be the address you and your audience open Claper at, like `http://192.168.1.20:7742`, or a domain. Accounts are made by registering in the browser, with no email check; set `ENABLE_ACCOUNT_CREATION` to false once yours exists. Slides are kept in the app's data folder.
