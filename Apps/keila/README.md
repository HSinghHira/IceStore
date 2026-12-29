---
site: https://www.keila.io
source: https://github.com/pentacent/keila
screenshots: [Campaign editor, Block editor, Markdown editor]
keywords: [newsletter, email marketing, campaigns, mailing list, sign-up forms, Mailchimp, Listmonk, Sendy]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: URL_PORT
    group: General
    default: "7733"
    description: >-
      The port you open Keila at. Use 443 behind a reverse proxy with
      https.
  - name: URL_SCHEMA
    group: General
    default: "http"
    description: >-
      http or https.
  - name: KEILA_PASSWORD
    group: First account
    default: ""
    description: >-
      Password of the first account. Leave empty for a random one.
  - name: DISABLE_REGISTRATION
    group: General
    default: ""
    description: >-
      Set true to stop new people signing up.
  - name: MAILER_SMTP_HOST
    group: System emails
    default: ""
    description: >-
      Mail server for sign-up and password reset emails.
  - name: MAILER_SMTP_PORT
    group: System emails
    default: "587"
    description: >-
      Port of the mail server.
  - name: MAILER_SMTP_USER
    group: System emails
    default: ""
    description: >-
      User name for the mail server.
  - name: MAILER_SMTP_PASSWORD
    group: System emails
    default: ""
    description: >-
      Password for the mail server.
  - name: MAILER_SMTP_FROM_EMAIL
    group: System emails
    default: ""
    description: >-
      Sender of system emails.
  - name: MAILER_ENABLE_STARTTLS
    group: System emails
    default: ""
    description: >-
      Set true to use STARTTLS.
  - name: MAILER_ENABLE_SSL
    group: System emails
    default: ""
    description: >-
      Set true to use SSL.
  - name: SECRET_KEY_BASE
    group: Secrets
    default: ""
    description: >-
      Made on the first start. Set one only to move an install.
---

# Keila

Keila is an open source alternative to Mailchimp. Build sign-up forms, keep your contact lists, write campaigns in a visual, Markdown or MJML editor and send them through your own SMTP server or a service like Amazon SES, Mailgun, Postmark or SendGrid. PostgreSQL runs inside the app.

## Features

- Sign-up forms with double opt-in
- Block, Markdown and MJML campaign editors
- Segments and custom contact data
- Opens, clicks and unsubscribes per campaign
- Sends through SMTP, SES, Mailgun, Postmark or SendGrid

## How to use

1. Open Keila from the your dashboard.
2. Sign in with the email and password in the CREDENTIALS banner of the app's logs.
3. Add a sender under Senders with your mail service, then create a form and a campaign.

## Before you install

`URL_HOST` must be the address you open Keila at, your ZimaOS IP or a domain, or the pages will not load right. The first account, its password and Keila's secrets are made on the first start and shown in the CREDENTIALS banner in the app's logs. Campaigns are sent with the senders you add in Keila; set the `MAILER_SMTP_*` settings too if you want password reset emails.
