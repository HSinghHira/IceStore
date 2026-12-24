---
site: https://hi.events
source: https://github.com/HiEventsDev/Hi.Events
screenshots: [Organizer dashboard and event page]
keywords: [event management, ticketing, tickets, check in, registration, Eventbrite, Pretix, Tito]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_DISABLE_REGISTRATION
    group: Accounts
    default: "false"
    description: >-
      Set true to stop new registrations.
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      smtp to send emails, log to only write them to the log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Mail server.
  - name: MAIL_PORT
    group: Email
    default: ""
    description: >-
      Port of the mail server.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: MAIL_ENCRYPTION
    group: Email
    default: ""
    description: >-
      tls or ssl.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender of Hi.Events' emails.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Hi Events"
    description: >-
      Sender name.
  - name: STRIPE_PUBLIC_KEY
    group: Payments
    default: ""
    description: >-
      Stripe publishable key.
  - name: STRIPE_SECRET_KEY
    group: Payments
    default: ""
    description: >-
      Stripe secret key.
  - name: STRIPE_WEBHOOK_SECRET
    group: Payments
    default: ""
    description: >-
      Stripe webhook secret.
  - name: VITE_STRIPE_PUBLISHABLE_KEY
    group: Payments
    default: ""
    description: >-
      Stripe publishable key for the checkout page.
---

# Hi.Events

Hi.Events is an event management and ticketing platform. Build event pages, sell tickets with Stripe or take free registrations, add promo codes, questions and capacity limits, and check attendees in from your phone. PostgreSQL and Redis run inside the app.

## Features

- Event pages and embeddable ticket widgets
- Paid, free and donation tickets with Stripe
- Promo codes, capacity and custom questions
- Check-in lists with QR codes
- Attendee, order and sales reports

## How to use

1. Open Hi.Events from the your dashboard.
2. Register. The first account creates your organisation.
3. Create an event, add tickets and publish its page.

## Before you install

`APP_FRONTEND_URL` must be the address you open Hi.Events at, like `http://192.168.1.20:7750`, or your domain. Emails are written to the log until you set a mail server with the `MAIL_*` settings, and paid tickets need a Stripe account. Uploads, the database and Redis are kept in the app's data folder.
