---
site: https://bagisto.com/
source: https://github.com/bagisto/bagisto
keywords: [ecommerce, online shop, store, shopping cart, Laravel, Shopify, WooCommerce, Magento]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: APP_CURRENCY
    group: Shop
    default: "USD"
    description: >-
      Default currency code, like EUR or NZD.
  - name: APP_LOCALE
    group: Shop
    default: "en"
    description: >-
      Default language code.
  - name: APP_TIMEZONE
    group: Shop
    default: ""
    description: >-
      Time zone for the shop. Blank uses the app's TZ.
  - name: QUEUE_CONNECTION
    group: Advanced
    default: "database"
    description: >-
      Where queued jobs go.
  - name: BROADCAST_CONNECTION
    group: Advanced
    default: "reverb"
    description: >-
      reverb sends live admin notifications; log turns them off.
  - name: SCHEDULER_AUTOSTART
    group: Advanced
    default: "true"
    description: >-
      false stops the scheduled jobs (cron).
  - name: JOB_LOG_DAYS
    group: Logs
    default: "14"
    description: >-
      Days of queue, Reverb and scheduler logs to keep.
---

# Bagisto

Bagisto is an online shop on Laravel and Vue. You get a storefront with categories, search, a cart and checkout, and an admin for products, stock, orders, invoices, shipments, refunds, customers and promotions. It handles many channels, currencies and languages, and has CMS pages, a theme editor and reports. The image comes with MySQL, a queue worker, live admin notifications and the scheduler, and a demo store already set up.

## Features

- Storefront with categories, search, cart and checkout
- Products, variants, stock and price rules
- Orders, invoices, shipments and refunds
- Customers, groups, reviews and wishlists
- Many channels, currencies and languages
- Promotions, CMS pages, themes and reports

## How to use

1. Set PUBLIC_URL to the address you open the shop at, like http://[ZIMAOS-IP-ADDRESS]:7528, before you install.
2. Open the admin at /admin and sign in with admin@example.com and the password from the CREDENTIALS box in the app's log.
3. Change the admin email and password under My Account, then replace the demo catalog under Catalog and set your payment and shipping methods under Configure.

## Before you install

Set `PUBLIC_URL` to the address you open the shop at, like `http://[ZIMAOS-IP-ADDRESS]:7528`, with your ZimaOS address in it. The shop starts with Bagisto's demo catalog. Sign in to the admin at `/admin` as `admin@example.com` with the password from the CREDENTIALS box in the app's log, then change the email and password under My Account. Email (SMTP) and payment methods are set inside the admin under Configure. The image is large, about 3.3 GB.
