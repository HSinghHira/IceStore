---
site: https://github.com/olivierlambert/calrs
source: https://github.com/olivierlambert/calrs
screenshots: [Dashboard, Bookings, Booking page, Event types]
keywords: [scheduling, booking, calendar, caldav, meetings, Cal.com, Calendly]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: CALRS_SMTP_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, for booking emails.
  - name: CALRS_SMTP_PORT
    group: Email
    default: "587"
    description: >-
      The mail server port.
  - name: CALRS_SMTP_USERNAME
    group: Email
    default: ""
    description: >-
      The mail server user name.
  - name: CALRS_SMTP_PASSWORD
    group: Email
    default: ""
    description: >-
      The mail server password.
  - name: CALRS_SMTP_FROM_EMAIL
    group: Email
    default: ""
    description: >-
      The address emails come from.
  - name: CALRS_SMTP_FROM_NAME
    group: Email
    default: ""
    description: >-
      The name emails come from.
  - name: CALRS_SMTP_TLS_MODE
    group: Email
    default: "starttls"
    description: >-
      starttls, tls or none.
  - name: CALRS_TRUSTED_PROXIES
    group: Web
    default: ""
    description: >-
      Reverse proxy addresses whose forwarded headers calrs trusts.
  - name: CALRS_ALLOW_PRIVATE_HOSTS
    group: Calendars
    default: ""
    description: >-
      Home network hosts or IPs that calrs may reach as CalDAV servers,
      split by commas, like 192.168.1.20 or radicale.
  - name: CALRS_SYNC_CONCURRENCY
    group: Calendars
    default: ""
    description: >-
      How many calendars sync at once. Leave empty for the default.
---

# calrs

calrs is a scheduling app written in Rust. Connect your CalDAV calendars, make event types with your free times, and share booking links. People pick a time, and the meeting lands in your calendar.

## Features

- Booking links for event types
- Reads your free and busy time from CalDAV calendars
- Teams with round-robin and group links
- Email confirmations and reminders
- Reschedule and cancel links
- Themes, light and dark

## How to use

1. Open calrs and make your account. The first account becomes the admin.
2. Add your CalDAV calendar under Sources.
3. Make an event type and share its booking link.

## Before you install

Replace `[ZIMAOS-IP-ADDRESS]` in `CALRS_BASE_URL` with your ZimaOS IP address before you install; booking links use it. The first account you make becomes the admin.
