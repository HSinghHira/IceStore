---
site: https://www.invoiceplane.com/
source: https://github.com/InvoicePlane/InvoicePlane
screenshots: [Dashboard]
keywords: [invoices, invoicing, quotes, billing, payments, clients, accounting, FreshBooks, Invoice Ninja]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: PUBLIC_URL
    group: General
    default: ""
    description: >-
      The address in links and emails. Empty means the address in your browser.
  - name: DEFAULT_ADMIN_EMAIL
    group: General
    default: "admin@localhost"
    description: >-
      The admin email made on the first start.
  - name: DEFAULT_ADMIN_NAME
    group: General
    default: "admin"
    description: >-
      The admin name made on the first start.
  - name: DEFAULT_LANGUAGE
    group: General
    default: "english"
    description: >-
      The language.
  - name: ENABLE_DEBUG
    group: General
    default: "false"
    description: >-
      Set to true to show error details.
  - name: X_FRAME_OPTIONS
    group: Security
    default: "SAMEORIGIN"
    description: >-
      Who may show InvoicePlane in a frame.
  - name: ENABLE_X_CONTENT_TYPE_OPTIONS
    group: Security
    default: "true"
    description: >-
      Send the X-Content-Type-Options header.
  - name: SESS_EXPIRATION
    group: Sessions
    default: "864000"
    description: >-
      How long you stay signed in
  - name: SESS_MATCH_IP
    group: Sessions
    default: "true"
    description: >-
      Sign people out when their IP address changes.
  - name: SESS_REGENERATE_DESTROY
    group: Sessions
    default: "false"
    description: >-
      Remove old session data when the session ID changes.
  - name: LEGACY_CALCULATION
    group: Invoices
    default: "false"
    description: >-
      Use the old way of working out taxes and discounts.
  - name: ENABLE_INVOICE_DELETION
    group: Invoices
    default: "false"
    description: >-
      Set to true to allow deleting sent invoices.
  - name: DISABLE_READ_ONLY
    group: Invoices
    default: "false"
    description: >-
      Set to true to allow editing sent invoices.
  - name: PASSWORD_RESET_IP_MAX_ATTEMPTS
    group: Security
    default: "5"
    description: >-
      Password reset tries allowed per IP address.
  - name: PASSWORD_RESET_IP_WINDOW_MINUTES
    group: Security
    default: "60"
    description: >-
      The time window for those tries
  - name: PASSWORD_RESET_EMAIL_MAX_ATTEMPTS
    group: Security
    default: "3"
    description: >-
      Password reset emails allowed per address.
  - name: PASSWORD_RESET_EMAIL_WINDOW_HOURS
    group: Security
    default: "1"
    description: >-
      The time window for those emails
  - name: SUMEX_SETTINGS
    group: Sumex
    default: "false"
    description: >-
      Turn on Swiss Sumex invoices.
  - name: SUMEX_URL
    group: Sumex
    default: ""
    description: >-
      The Sumex server address.
  - name: CUSTOM_TEMPLATES_FOLDER
    group: Templates
    default: "/var/www/html/templates/"
    description: >-
      The folder for your own templates.
  - name: CUSTOM_INVOICE_TEMPLATES_PDF
    group: Templates
    default: ""
    description: >-
      Your PDF invoice templates.
  - name: CUSTOM_INVOICE_TEMPLATES_PUBLIC
    group: Templates
    default: ""
    description: >-
      Your web invoice templates.
  - name: CUSTOM_QUOTE_TEMPLATES_PDF
    group: Templates
    default: ""
    description: >-
      Your PDF quote templates.
  - name: CUSTOM_QUOTE_TEMPLATES_PUBLIC
    group: Templates
    default: ""
    description: >-
      Your web quote templates.
---

# InvoicePlane

InvoicePlane is a self-hosted invoicing app for freelancers and small businesses. Keep a list of clients, make quotes and turn them into invoices, send them by email as PDFs, take payments online and record the ones you get. Recurring invoices, tax rates, products, custom fields and your own templates are all there. MariaDB runs inside this one app.

## Features

- Clients, quotes and invoices with PDF export
- Recurring invoices and payment reminders
- Online payments and payment records
- Products, tax rates and custom fields
- Your own invoice and quote templates
- Reports on sales, payments and tax

## How to use

1. Open the app and sign in with the email and password from the CREDENTIALS box in the app log.
2. Fill in your company details under Settings.
3. Add a client, then make a quote or an invoice.

## Before you install

The admin account (admin@localhost) is made on the first start with a password made for your install, shown in the CREDENTIALS box in the app log. Links follow the address in your browser; set PUBLIC_URL only if emails need a fixed address.
