---
site: https://invoiceshelf.com
source: https://github.com/InvoiceShelf/InvoiceShelf
screenshots: [Dashboard, New invoice]
keywords: [invoices, estimates, billing, payments, expenses, accounting, Crater, FreshBooks, Invoice Ninja]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: MAIL_MAILER
    group: Email
    default: "smtp"
    description: >-
      How InvoiceShelf sends email: smtp, sendmail or log. You can also
      set this in the app.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Your mail server. Set MAIL_PORT, MAIL_USERNAME, MAIL_PASSWORD and
      MAIL_ENCRYPTION too.
  - name: SCHEDULER_ENABLED
    group: Jobs
    default: "true"
    description: >-
      false stops the built-in scheduler that makes recurring invoices.
  - name: SANCTUM_STATEFUL_DOMAINS
    group: Web
    default: "*"
    description: >-
      The host names that may sign in, comma separated. The default allows
      any.
  - name: DB_CONNECTION
    group: Database
    default: "sqlite"
    description: >-
      mysql, mariadb or pgsql uses your own database server. Set DB_HOST,
      DB_PORT, DB_DATABASE, DB_USERNAME and DB_PASSWORD too.
---

# InvoiceShelf

InvoiceShelf is an invoicing app for freelancers and small businesses. Send invoices and estimates, record payments and expenses, set up recurring invoices, and see your sales and profit at a glance.

## Features

- Invoices and estimates with PDF templates
- Recurring invoices made for you on schedule
- Payments, expenses and reports
- Customers and items you can reuse
- Several companies, currencies, taxes and languages
- Customer portal and email sending
- Users with roles
- Laravel scheduler inside, no cron needed

## How to use

1. Open InvoiceShelf and follow the setup. Keep the SQLite database it shows.
2. For Domain Verification, type your ZimaOS IP address and port 7438.
3. Create your admin account and your company, then make your first invoice.

## Before you install

Set APP_URL to http://[ZIMAOS-IP-ADDRESS]:7438 with your ZimaOS IP address. Then open InvoiceShelf and follow its setup. When it asks for Domain Verification, type your ZimaOS IP address and port, like `192.168.1.5:7438`.
