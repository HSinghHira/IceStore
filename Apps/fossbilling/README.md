---
site: https://fossbilling.org/
source: https://github.com/FOSSBilling/FOSSBilling
screenshots: [Admin dashboard, Client area]
keywords: [billing, invoicing, hosting, client management, whmcs, payments, helpdesk, WHMCS, Blesta]
services:
  - { name: Client area, path: /, icon: globe }
  - { name: Admin area, path: /admin, icon: server }
---

# FOSSBilling

FOSSBilling is a free billing and client management system for selling hosting, domains, licenses and other services. Clients order, pay and open support tickets in the client area; you manage products, invoices, payment gateways and servers in the admin area. MariaDB is inside the app.

## Features

- Products, orders, invoices and recurring billing
- Payment gateways like PayPal and Stripe
- Client area with support tickets and knowledge base
- Hosting server and domain registrar modules
- Email templates, taxes and many currencies
- Themes, extensions and an API

## How to use

1. Open FOSSBilling from your dashboard. The installer opens on the first visit.
2. Accept the license. The database fields are already filled in.
3. Enter your admin name, email and password, then finish the install.
4. Sign in to the admin area at /admin.

## Before you install

FOSSBilling starts with its web installer: open the app right after you install it. The database fields are filled in for you (the database password is also in the app's logs, in the box marked CREDENTIALS), and you choose the admin email and password. Then sign in at `http://[ZIMAOS-IP-ADDRESS]:7479/admin`. MariaDB runs inside the app; the database, `config.php` and uploads are all in the data folder. Email, payment gateways and other settings are set in the admin area.
