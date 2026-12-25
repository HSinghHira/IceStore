---
site: https://inventree.org
source: https://github.com/inventree/InvenTree
keywords: [inventory, parts, stock, electronics, BOM, suppliers, purchase orders, PartKeepr, Odoo]
screenshots: [Parts in a category, Part details]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: INVENTREE_LOG_LEVEL
    group: Server
    default: "WARNING"
    description: >-
      How much is written to the log (DEBUG
  - name: INVENTREE_PLUGINS_ENABLED
    group: Server
    default: "True"
    description: >-
      Set to False to turn plugins off.
  - name: INVENTREE_GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      How many web workers run at once.
  - name: INVENTREE_BACKGROUND_WORKERS
    group: Server
    default: "2"
    description: >-
      How many background workers run at once.
  - name: INVENTREE_EMAIL_HOST
    group: Email
    default: ""
    description: >-
      SMTP server for emails.
  - name: INVENTREE_EMAIL_PORT
    group: Email
    default: "25"
    description: >-
      SMTP port.
  - name: INVENTREE_EMAIL_USERNAME
    group: Email
    default: ""
    description: >-
      SMTP user name.
  - name: INVENTREE_EMAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      SMTP password.
  - name: INVENTREE_EMAIL_TLS
    group: Email
    default: "False"
    description: >-
      Set to True for STARTTLS.
  - name: INVENTREE_EMAIL_SSL
    group: Email
    default: "False"
    description: >-
      Set to True for SMTP over SSL.
  - name: INVENTREE_EMAIL_SENDER
    group: Email
    default: ""
    description: >-
      Address emails come from.
  - name: INVENTREE_ADMIN_USER
    group: First start
    default: "admin"
    description: >-
      User name of the admin account made on the first start.
---

# InvenTree

InvenTree is an open source inventory system for parts and stock. It is popular with electronics makers, labs and small factories: keep parts with their suppliers and prices, track where each item is stored, plan builds from bills of materials and handle purchase and sales orders. PostgreSQL, Redis, the web server and the background worker all run inside this one app.

## Features

- Parts with categories, parameters, pictures and files
- Stock in locations, with serial numbers and batches
- Bills of materials and build orders
- Suppliers, manufacturers, purchase and sales orders
- Label and report printing
- Barcodes, a phone app, a REST API and plugins

## How to use

1. Set PUBLIC_URL to your ZimaOS address before you install.
2. Sign in as admin with the password from the app log.
3. Add part categories, stock locations and your first parts.

## Before you install

**Set `PUBLIC_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7807`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP. InvenTree refuses sign-ins from any other address. The admin password is in the CREDENTIALS box in the app log.
