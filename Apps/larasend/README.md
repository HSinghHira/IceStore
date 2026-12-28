---
site: https://github.com/savvyagents/larasend
source: https://github.com/savvyagents/larasend
screenshots: [Activity dashboard]
keywords: [transactional email, Amazon SES, Cloudflare Email, email API, Laravel, Postmark, Resend, Mailgun]
variables:
  - name: LARASEND_OPEN_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      true lets anyone sign up after the first user.
  - name: LARASEND_CONTROL_MAILER
    group: Email
    default: ""
    description: >-
      Mailer for sign-in and invitation emails, separate from your sending
      sources. Blank turns verification emails off.
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      Laravel mailer for Larasend's own emails (smtp, ses, log).
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for Larasend's own emails.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      SMTP port.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address for Larasend's own emails.
  - name: TRUSTED_PROXIES
    group: Network
    default: ""
    description: >-
      Reverse proxies to trust for client addresses (use * behind one proxy).
  - name: LOG_LEVEL
    group: Logging
    default: "debug"
    description: >-
      Log level (debug, info, warning, error).
---

# Larasend

Larasend is a control panel and HTTP API for the transactional email your apps send. Apps send through a simple POST /api/emails call or the Laravel mail transport, and Larasend queues each message and delivers it through your own Amazon SES account or Cloudflare Email Service. It keeps an activity log with previews and headers, tracks deliveries, bounces, complaints, opens and clicks, manages suppressions and API keys per project, and has a shared team inbox for replies.

## Features

- Simple HTTP API and a Laravel mail transport
- Sends through Amazon SES or Cloudflare Email Service
- Activity log with previews, headers and resend
- Delivery, bounce, complaint, open and click events
- Suppression lists and per-project API keys
- Team inbox with threads, replies and notes

## How to use

1. Open the app and create the first user.
2. Add a source with your Amazon SES or Cloudflare credentials and verify your domain.
3. Create a project API key and send mail with POST /api/emails or the Laravel transport.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in APP_URL with your ZimaOS IP address before you install. Create the first user right after installing. Sign-up then closes unless LARASEND_OPEN_REGISTRATION is true. Larasend sends through your own Amazon SES or Cloudflare account. SES delivery events need a public HTTPS address, so put a reverse proxy or tunnel in front and set APP_URL to it.
