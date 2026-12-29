---
site: https://github.com/LibreBooking/librebooking
source: https://github.com/LibreBooking/librebooking
screenshots: [Schedule, Availability, Reservations]
keywords: [booking, scheduling, rooms, desks, resources, calendar, reservations]
services:
  - { name: Web page, path: /Web/, icon: globe }
variables:
  - name: LB_DEFAULT_TIMEZONE
    group: General
    default: ""
    description: >-
      Time zone for bookings, like Europe/London. Blank uses the app's
      time zone.
  - name: LB_LOGGING_LEVEL
    group: General
    default: ""
    description: >-
      Log level: none, error, warning, info or debug.
---

# LibreBooking

LibreBooking is a resource scheduling system. People book rooms, desks, vehicles or equipment in a shared calendar, with quotas, approval rules, reminders and reports for the admins. MariaDB runs inside the app.

## Features

- Calendar booking for rooms, desks, equipment and more
- Approval rules, quotas and blackout times
- Recurring bookings, reminders and waiting lists
- Groups, roles and per-resource permissions
- Reports and calendar feeds

## How to use

1. Open the install page, enter the install password from the app's log and press Run.
2. Register the first account. It becomes the admin.
3. Add your resources and schedules under Application Management.

## Before you install

`LB_SCRIPT_URL` must be the address of LibreBooking's Web folder, like `http://192.168.1.20:7755/Web`. The first time, open `/Web/install`, enter the install password from the CREDENTIALS box in the app's log and press Run; the database is already set up. The settings file and uploads are kept in the app's data folder.
