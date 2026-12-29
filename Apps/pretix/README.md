---
site: https://pretix.eu
source: https://github.com/pretix/pretix
screenshots: [Webhooks]
keywords: [tickets, events, ticket shop, conferences, registration, check-in, Eventbrite, Tito]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PRETIX_CURRENCY
    group: Shop
    default: "EUR"
    description: >-
      The default currency for new events
  - name: PRETIX_INSTANCE_NAME
    group: Shop
    default: "pretix"
    description: >-
      Name of your pretix shown in emails and pages.
  - name: PRETIX_REGISTRATION
    group: Accounts
    default: "off"
    description: >-
      Set to on to let anyone make an account in the admin area.
  - name: PRETIX_MAIL_FROM
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: PRETIX_MAIL_HOST
    group: Email
    default: "localhost"
    description: >-
      SMTP server for emails.
  - name: PRETIX_MAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: PRETIX_MAIL_USER
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: PRETIX_MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: PRETIX_MAIL_TLS
    group: Email
    default: "off"
    description: >-
      Set to on for STARTTLS.
  - name: PRETIX_MAIL_SSL
    group: Email
    default: "off"
    description: >-
      Set to on for SMTP over SSL.
  - name: NUM_WORKERS
    group: Server
    default: "2"
    description: >-
      How many web workers run at once.
---

# pretix

pretix is a ticket shop for events of any size, from a small workshop to a large conference. Make an event, add ticket types, prices and questions, and sell online with your own shop page. Attendees get PDF tickets with QR codes, and you check them in with the pretix apps. PostgreSQL, Redis, the web server and the task worker all run in this one app.

## Features

- Ticket shop with ticket types, add-ons, vouchers and seating
- PDF tickets, wallet passes and QR codes
- Invoices, refunds and many payment providers
- Check-in with the pretixSCAN apps
- Event series, waiting lists and questions for attendees
- Plugins and a REST API

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Sign in at /control/ with the email and password from the app log.
3. Make an organizer, then an event, and add your tickets.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7808`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. The admin email and password are in the CREDENTIALS box in the app log. pretix's image is for Intel and AMD (amd64) machines only.
