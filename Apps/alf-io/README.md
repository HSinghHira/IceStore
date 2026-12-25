---
site: https://alf.io
source: https://github.com/alfio-event/alf.io
keywords: [tickets, events, conference, registration, check-in, Eventbrite, Pretix]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ALFIO_JAVA_OPTS
    group: Server
    default: ""
    description: >-
      Extra Java options, like -Xmx1g to give alf.io more memory.
---

# alf.io

alf.io is a ticket shop for events, meetups and conferences, like Eventbrite but on your own server. Create an event, set ticket types and prices, take payments with Stripe, PayPal or bank transfer, and check people in at the door with the phone app. PostgreSQL runs inside the app.

## Features

- Events with many ticket categories, discounts and promo codes
- Payments with Stripe, PayPal, Mollie or bank transfer
- Invoices, waiting lists and attendee forms
- Check-in app for phones and badge printing
- Many languages

## How to use

1. Open alf.io at /admin and sign in as admin with the password from the app log.
2. Under Configuration, set your shop's address (Base URL) and email settings.
3. Create your organization and your first event.

## Before you install

Sign in at `/admin` with user name `admin` and the password from the CREDENTIALS box in the app log. Then set the Base URL and email settings under Configuration; payment providers are set up there too.
