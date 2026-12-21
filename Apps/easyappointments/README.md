---
site: https://easyappointments.org/
source: https://github.com/alextselegidis/easyappointments
keywords: [appointments, booking, scheduling, calendar, Calendly]
screenshots: [Staff calendar, Booking page]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: LANGUAGE
    group: General
    default: "english"
    description: >-
      Interface language, like german or french.
  - name: DEBUG_MODE
    group: General
    default: "FALSE"
    description: >-
      Set TRUE for error details (troubleshooting only).
  - name: MAIL_PROTOCOL
    group: Email
    default: "mail"
    description: >-
      Set smtp to send through your mail server.
  - name: MAIL_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server.
  - name: MAIL_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: MAIL_SMTP_AUTH
    group: Email
    default: "0"
    description: >-
      Set 1 when the mail server needs a login.
  - name: MAIL_SMTP_USER
    group: Email
    default: ""
    description: >-
      Mail server user name.
  - name: MAIL_SMTP_PASS
    group: Email
    default: ""
    description: >-
      Mail server password.
  - name: MAIL_SMTP_CRYPTO
    group: Email
    default: "tls"
    description: >-
      tls or ssl.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Who the emails come from.
  - name: MAIL_FROM_NAME
    group: Email
    default: ""
    description: >-
      The sender name.
  - name: GOOGLE_SYNC_FEATURE
    group: Google Calendar
    default: "FALSE"
    description: >-
      Set TRUE to sync with Google Calendar.
  - name: GOOGLE_CLIENT_ID
    group: Google Calendar
    default: ""
    description: >-
      Google OAuth client ID.
  - name: GOOGLE_CLIENT_SECRET
    group: Google Calendar
    default: ""
    description: >-
      Google OAuth client secret.
---

# Easy!Appointments

Easy!Appointments is an online booking system. Customers pick a service, a provider and a free time slot on your booking page, and you manage the calendar, working plans and customers in the back office. It can sync with Google Calendar and send email confirmations. MariaDB is built in, so it is one container with nothing else to set up.

## Features

- Public booking page for your services
- Providers, services, working plans and breaks
- Calendar for staff, with customers and notes
- Email notifications and Google Calendar sync
- Many languages and a REST API

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in BASE_URL with your ZimaOS IP.
2. Open Easy!Appointments right away and finish the installer to make the admin.
3. Add your services and providers, then share the booking page.

## Before you install

Set BASE_URL to the address customers and staff open it at before you install.

The first visit runs the installer, which makes the admin account; do it right after installing. The database is already connected.
