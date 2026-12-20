---
site: https://invoiceninja.com
source: https://github.com/invoiceninja/invoiceninja
keywords: [invoices, invoicing, billing, payments, quotes, expenses, time tracking, FreshBooks, QuickBooks]
screenshots: [Invoices, Client, Client portal]
services:
  - { name: Invoice Ninja, path: /, icon: globe }
variables:
  - name: MAIL_MAILER
    group: Email
    default: "log"
    description: >-
      How emails are sent. Set to smtp to send through your mail server.
      With log, emails are only written to the log.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server, like smtp.gmail.com.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      Your mail server port, usually 587 or 465.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      The user name for your mail server.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      The password for your mail server.
  - name: MAIL_ENCRYPTION
    group: Email
    default: "tls"
    description: >-
      tls for port 587, ssl for port 465.
  - name: MAIL_SCHEME
    group: Email
    default: "smtp"
    description: >-
      smtp, or smtps for a server that uses SSL from the start (port 465).
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: "the IN_USER_EMAIL address"
    description: >-
      The address emails are sent from.
  - name: MAIL_FROM_NAME
    group: Email
    default: "Invoice Ninja"
    description: >-
      The name emails are sent from.
  - name: REQUIRE_HTTPS
    group: Server
    default: "false"
    description: >-
      Set to true only when Invoice Ninja is behind a reverse proxy with
      https and PUBLIC_URL starts with https://.
  - name: TRUSTED_PROXIES
    group: Server
    default: "*"
    description: >-
      Which reverse proxies to trust, comma separated. * trusts any.
  - name: APP_DEBUG
    group: Server
    default: "false"
    description: >-
      Set to true to show error details while fixing a problem. Turn it off
      again after.
  - name: PDF_GENERATOR
    group: Server
    default: "snappdf"
    description: >-
      What makes PDFs. snappdf uses the browser built into the image;
      hosted_ninja uses Invoice Ninja's online service.
  - name: GOOGLE_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client ID, to sign in with Google.
  - name: GOOGLE_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Google OAuth client secret.
  - name: MICROSOFT_CLIENT_ID
    group: Sign-in
    default: ""
    description: >-
      Microsoft app client ID, to sign in with Microsoft.
  - name: MICROSOFT_CLIENT_SECRET
    group: Sign-in
    default: ""
    description: >-
      Microsoft app client secret.
  - name: MICROSOFT_TENANT_ID
    group: Sign-in
    default: ""
    description: >-
      Microsoft tenant ID.
  - name: NORDIGEN_SECRET_ID
    group: Bank feeds
    default: ""
    description: >-
      GoCardless (Nordigen) secret ID, to import bank transactions.
  - name: NORDIGEN_SECRET_KEY
    group: Bank feeds
    default: ""
    description: >-
      GoCardless (Nordigen) secret key.
  - name: GOOGLE_MAPS_API_KEY
    group: Features
    default: ""
    description: >-
      Google Maps key, to show client addresses on a map.
---

# Invoice Ninja

Invoice Ninja sends invoices and quotes, takes payments and keeps track of clients, expenses and hours worked. Clients get their own portal to see and pay invoices. MariaDB and the web server are built in, in one container.

## Features

- Invoices, quotes, credits and recurring invoices, as PDF or by email
- Online payments with Stripe, PayPal and many more gateways
- Client portal where clients view, approve and pay
- Expenses, vendors, purchase orders and products
- Projects, tasks and a time tracker that turns hours into invoices
- Reports, many currencies and languages, and several companies in one account

## How to use

1. Set `PUBLIC_URL` to `http://[ZIMAOS-IP-ADDRESS]:7153` with your ZimaOS IP before you install.
2. Open `http://[ZIMAOS-IP-ADDRESS]:7153` and sign in with the email and password from the app log (CREDENTIALS).
3. Fill in your company details and logo in Settings.
4. Add a client, then make your first invoice.

## Before you install

**You must set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7153`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7153`. Invoice Ninja only works at exactly that address; until it is set, other devices see a page saying what to change. Put your own email in `IN_USER_EMAIL`; leave `IN_PASSWORD` empty to get a made password, shown in the app log under CREDENTIALS. Both are used only on the very first start, which takes about 5 minutes. Emails are only written to the log until you add a mail server (`MAIL_MAILER=smtp` and the other Email settings in the Variables tab).
