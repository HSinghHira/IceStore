---
site: https://ledgersmb.org
source: https://github.com/ledgersmb/LedgerSMB
keywords: [accounting, bookkeeping, erp, invoicing, general ledger, inventory, payroll, QuickBooks, Xero]
services:
  - { name: Sign in, path: /login.pl, icon: globe }
  - { name: Setup, path: /setup.pl, icon: server }
variables:
  - name: LSMB_MAIL_SMTPHOST
    group: Email (SMTP)
    default: ""
    description: >-
      Your mail server, for sending invoices by email.
  - name: LSMB_MAIL_SMTPPORT
    group: Email (SMTP)
    default: "25"
    description: >-
      Mail server port.
  - name: LSMB_MAIL_SMTPTLS
    group: Email (SMTP)
    default: ""
    description: >-
      Set to yes to use TLS.
  - name: LSMB_MAIL_SMTPUSER
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server user name.
  - name: LSMB_MAIL_SMTPPASS
    group: Email (SMTP)
    default: ""
    description: >-
      Mail server password.
  - name: LSMB_WORKERS
    group: Server
    default: "5"
    description: >-
      How many worker processes serve the web pages.
---

# LedgerSMB

LedgerSMB is double-entry accounting and ERP for small and medium businesses. Keep the general ledger, send invoices and quotes, track customers, vendors, inventory and payments, and run financial reports. Each company is its own database, and PostgreSQL runs inside the app.

## Features

- General ledger, accounts payable and receivable
- Invoices, quotes, orders and payments
- Inventory, parts and services
- Multi-currency and tax handling
- Financial reports like balance sheet and income statement
- Several companies and users with permissions

## How to use

1. Open LedgerSMB setup at http://[ZIMAOS-IP-ADDRESS]:7782/setup.pl and sign in with the database admin from the app's logs.
2. Enter a company name, pick a chart of accounts and create the first user.
3. Sign in at http://[ZIMAOS-IP-ADDRESS]:7782/login.pl with that user and company.

## Before you install

Set up your first company at `http://[ZIMAOS-IP-ADDRESS]:7782/setup.pl`: sign in with the database admin user and password from the CREDENTIALS box in the app's logs, type a company name, pick a chart of accounts and create your user. Then sign in at `/login.pl`. PostgreSQL runs inside the app.
