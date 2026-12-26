---
site: https://freescout.net/
source: https://github.com/freescout-help-desk/freescout
screenshots: [Mailbox, Conversation, Desktop and mobile]
keywords: [help desk, shared mailbox, support, tickets, email, customer service, Help Scout, Zendesk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: Accounts
    default: "admin@example.com"
    description: >-
      Email of the first admin. Used only on the very first start.
  - name: FREESCOUT_APP_LOCALE
    group: General
    default: "en"
    description: >-
      Default language, like de, fr or es.
  - name: FREESCOUT_MAIL_DRIVER
    group: Email
    default: ""
    description: >-
      How FreeScout sends system emails: smtp, or leave it out to set mail per mailbox.
  - name: FREESCOUT_MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for system emails.
  - name: FREESCOUT_MAIL_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: FREESCOUT_MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: FREESCOUT_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: FREESCOUT_MAIL_ENCRYPTION
    group: Email
    default: ""
    description: >-
      tls or ssl.
  - name: FREESCOUT_MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender of system emails.
  - name: ENABLE_AUTO_UPDATE
    group: Server
    default: "TRUE"
    description: >-
      Updates the FreeScout files in the data folder when the image is newer.
  - name: SCHEDULER_TYPE
    group: Server
    default: "service"
    description: >-
      service or cron: how fetching mail and other scheduled jobs run.
---

# FreeScout

FreeScout turns your support email addresses into shared mailboxes. Every email becomes a conversation your team can assign, answer, note and close, with saved replies, tags, follow-ups and customer history, and nobody answers twice. It fetches mail over IMAP and sends over SMTP, and modules add a knowledge base, chat, satisfaction ratings, time tracking and much more. MariaDB is inside the app.

## Features

- Shared mailboxes for any number of email addresses
- Assign, tag, follow and close conversations
- Saved replies, internal notes and collision detection
- Customer profiles with past conversations
- Email, browser and mobile app notifications
- Modules for knowledge base, chat, ratings, workflows and more

## How to use

1. Open FreeScout and sign in with the email and password from the CREDENTIALS box in the app's log.
2. Go to Manage, Mailboxes, New Mailbox, and enter your support address with its IMAP and SMTP settings.
3. Invite your team under Manage, Users.

## Before you install

FreeScout needs your ZimaOS address: set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7496` with your IP, because links in emails use it. The first admin is made for you; its email and password are in the CREDENTIALS box in the app's log. Then add a mailbox with your email account's IMAP and SMTP settings. Every `.env` setting of FreeScout can be set as a variable with `FREESCOUT_` in front.
