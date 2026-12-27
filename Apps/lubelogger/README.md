---
site: https://lubelogger.com
source: https://github.com/hargata/lubelog
screenshots: [Dashboard, Garage, Service records, Planner]
keywords: [vehicle, car maintenance, fuel tracker, mileage, service records, reminders, garage, Fuelly]
variables:
  - name: LUBELOGGER_DOMAIN
    group: Server
    default: ""
    description: >-
      LubeLogger's address, like http://192.168.1.20:7541. Used for links
      in emails.
  - name: LUBELOGGER_LOCALE_OVERRIDE
    group: Server
    default: ""
    description: >-
      A locale for numbers and money, like en_GB or de_DE. Leave it out to
      use the default.
  - name: LUBELOGGER_OPEN_REGISTRATION
    group: Sign-up and accounts
    default: "false"
    description: >-
      Set to true so anyone can make an account without a token once sign-
      in is on.
  - name: LUBELOGGER_COOKIE_LIFESPAN
    group: Sign-up and accounts
    default: "7"
    description: >-
      How many days you stay signed in.
  - name: LUBELOGGER_MOTD
    group: Server
    default: ""
    description: >-
      A message shown on the sign-in page.
  - name: MailConfig__EmailServer
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server, like smtp.gmail.com. Needed for reminder emails
      and sign-up tokens.
  - name: MailConfig__Port
    group: Email (SMTP)
    default: ""
    description: >-
      Your email server port, usually 587 or 465.
  - name: MailConfig__EmailFrom
    group: Email (SMTP)
    default: ""
    description: >-
      The address emails come from.
  - name: MailConfig__Username
    group: Email (SMTP)
    default: ""
    description: >-
      The user name for your email server.
  - name: MailConfig__Password
    group: Email (SMTP)
    default: ""
    description: >-
      The password for your email server.
  - name: LUBELOGGER_WEBHOOK
    group: Features
    default: ""
    description: >-
      A webhook address that gets a message when records change.
---

# LubeLogger

LubeLogger is a vehicle maintenance and fuel tracker. Log every service, repair, upgrade, tax payment and fill-up for your cars, bikes or boats, keep the receipts with them, and get reminders before the next service is due.

## Features

- Service, repair, upgrade, tax and fuel records for each vehicle
- Fuel economy in MPG, L/100km or km/L
- Reminders by date or odometer, with email notices
- Attach receipts and invoices to records
- Planner board for upcoming work, and a dashboard with costs
- CSV import and export, including imports from Fuelly

## How to use

1. Open LubeLogger from the your dashboard.
2. Add your first vehicle on the Garage page.
3. To turn on sign-in, open Settings, tick Enable Authentication and choose a user name and password.

## Before you install

There is no login at first: anyone on your network can open LubeLogger. To add one, open Settings, tick Enable Authentication and pick a root user name and password; then you can invite more users with tokens. Email for reminders and sign-up tokens is set with the MailConfig settings in the Variables tab; add them in the app settings. Your data is in `/DATA/AppData/lubelogger/data`. The app starts in a few seconds.
