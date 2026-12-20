---
site: https://akaunting.com/
source: https://github.com/akaunting/akaunting
keywords: [accounting, invoices, bookkeeping, small business, expenses, finance, QuickBooks, Xero]
screenshots: [Dashboard, New invoice, Client portal]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWORD
    group: First install
    default: ""
    description: >-
      The admin's password. Empty makes one for you (shown in the
      logs).
  - name: COMPANY_EMAIL
    group: First install
    default: "company@example.com"
    description: >-
      Your company's email.
  - name: LOCALE
    group: First install
    default: "en-GB"
    description: >-
      Language, like en-US or de-DE.
  - name: DB_PREFIX
    group: First install
    default: "ak_"
    description: >-
      Table name prefix.
---

# Akaunting

Akaunting is accounting software for small businesses. Send invoices and track bills, manage customers and vendors, follow your bank accounts and see reports like profit and loss. It installs itself on the first start, with MariaDB built in and its own admin password.

## Features

- Invoices, bills, payments and recurring transactions
- Customers, vendors and a client portal
- Bank accounts, transfers and reconciliation
- Reports - profit and loss, tax and cash flow
- Multi-currency, many languages and an app store

## How to use

1. Open the app's logs and find the box marked CREDENTIALS.
2. Sign in with that email and password.
3. Add your first customer and send an invoice.

## Before you install

Akaunting installs itself on the first start (a few minutes); the admin email and password are in the app's logs (the box marked CREDENTIALS).

Akaunting's settings file (.env) is kept in /DATA/AppData/akaunting/icestore so it survives updates. Back up that folder.
