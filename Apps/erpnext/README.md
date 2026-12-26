---
site: https://frappe.io/erpnext
source: https://github.com/frappe/erpnext
screenshots: [Profit and loss report]
keywords: [ERP, accounting, inventory, invoicing, CRM, HR, manufacturing, Odoo, SAP, QuickBooks]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: GUNICORN_WORKERS
    group: Server
    default: "2"
    description: >-
      How many web worker processes run. More handles more people at once and uses more memory.
  - name: GUNICORN_THREADS
    group: Server
    default: "4"
    description: >-
      Threads per web worker.
  - name: GUNICORN_TIMEOUT
    group: Server
    default: "120"
    description: >-
      Seconds before a slow web request is stopped.
  - name: CLIENT_MAX_BODY_SIZE
    group: Server
    default: "50m"
    description: >-
      Largest upload nginx accepts, like 100m.
  - name: PROXY_READ_TIMEOUT
    group: Server
    default: "120"
    description: >-
      Seconds nginx waits for a slow page.
---

# ERPNext

ERPNext runs a whole business: accounting with invoices, payments and reports, stock and warehouses, sales and purchase orders, CRM, projects and timesheets, HR and payroll, manufacturing with bills of materials, assets, a helpdesk and a website. Everything is customizable with custom fields, forms, workflows, print formats and reports, without code. This app is ERPNext on the Frappe framework with MariaDB, Redis, the background workers and the scheduler inside.

## Features

- Accounting: invoices, payments, taxes, bank reconciliation and financial reports
- Stock: items, warehouses, batches, serial numbers and valuation
- Selling and buying: quotations, orders, deliveries, receipts and a CRM
- Projects, timesheets, HR, payroll and assets
- Manufacturing with bills of materials and work orders
- Custom fields, workflows, print formats, reports and a REST API

## How to use

1. Open ERPNext and sign in as Administrator with the password from the CREDENTIALS box in the app's log.
2. The setup wizard asks for your language, country, company and first user.
3. Start from the Home workspace: add items, customers and suppliers, then your first invoice.

## Before you install

ERPNext opens on your network right away; there is nothing to set first. The first start takes five to ten minutes while the database is built. Sign in as `Administrator` with the password from the CREDENTIALS box in the app's log, then the setup wizard asks for your company. Set up email inside ERPNext under Email Account. Give the app at least 4 GB of memory. Back up the data and sites folders together.
