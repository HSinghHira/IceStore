---
site: https://www.notifuse.com
source: https://github.com/Notifuse/notifuse
keywords: [email marketing, newsletter, transactional email, journeys, mjml, Mailchimp, Brevo, Customer.io, Listmonk]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ROOT_EMAIL
    group: General
    default: ""
    description: >-
      Root account email. The setup wizard asks for it when empty.
  - name: API_ENDPOINT
    group: General
    default: ""
    description: >-
      The address you open Notifuse at. The setup wizard asks for it when
      empty.
  - name: SMTP_HOST
    group: System emails
    default: ""
    description: >-
      Mail server for sign-in codes. The setup wizard asks for it when
      empty.
  - name: SMTP_PORT
    group: System emails
    default: ""
    description: >-
      Port of the mail server.
  - name: SMTP_USERNAME
    group: System emails
    default: ""
    description: >-
      User name for the mail server.
  - name: SMTP_PASSWORD
    group: System emails
    default: ""
    description: >-
      Password for the mail server.
  - name: SMTP_FROM_EMAIL
    group: System emails
    default: ""
    description: >-
      Sender of system emails.
  - name: SMTP_FROM_NAME
    group: System emails
    default: ""
    description: >-
      Sender name of system emails.
  - name: SECRET_KEY
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Keep it with your backups.
  - name: LOG_LEVEL
    group: Logs
    default: "info"
    description: >-
      debug, info, warn or error.
---

# Notifuse

Notifuse sends newsletters, broadcasts and transactional emails from your own server. Design emails in a drag-and-drop editor, keep contacts and lists, build automated journeys and send through Amazon SES, Mailgun, Postmark, SparkPost, Mailjet or your SMTP server. PostgreSQL runs inside the app.

## Features

- Drag-and-drop email editor with MJML and Liquid templates
- Contacts, lists, segments and a notification center
- Broadcasts with A/B tests and automated journeys
- Transactional email API and webhooks
- Works with SES, Mailgun, Postmark, SparkPost, Mailjet and SMTP

## How to use

1. Open Notifuse from the your dashboard.
2. Finish the setup wizard with your email, the address you open Notifuse at and your mail server.
3. Sign in with the code sent to your email, then create a workspace.

## Before you install

The setup wizard asks for the root email, the address you open Notifuse at (like `http://192.168.1.20:7734`) and a mail server. Sign-ins use a code sent by email, so use a mail server that works. The database and Notifuse's encryption key are made on the first start and kept in the app's data folder; back it up, as the key is needed to read the data.
