---
site: https://sylius.com
source: https://github.com/Sylius/Sylius
screenshots: [Admin dashboard]
keywords: [e-commerce, online shop, webshop, Symfony, PHP, headless commerce, Shopify, Magento]
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the first administrator, used only when that account is made.
      Blank makes one.
  - name: MAILER_DSN
    group: Email
    default: "null://null"
    description: >-
      Mail server for order emails, for example
      smtp://user:password@smtp.example.com:587.
---

# Sylius

Sylius is an open source e-commerce platform built on Symfony. It comes with a ready shop for customers, an admin panel for products, orders, customers, promotions and channels, and a full API for headless shops and apps. Many channels, currencies, languages, taxes and shipping methods work out of the box, and the code is made to be changed.

## Features

- Ready shop front with basket and checkout
- Admin panel for products, orders, customers and promotions
- Many channels, currencies and languages
- Taxes, shipping methods and payment methods
- Catalog promotions and coupons
- Full REST API for headless shops

## How to use

1. Set SYLIUS_PUBLIC_URL to http://<your ZimaOS IP>:8493 in the app settings.
2. Open the shop to see the demo products, then open /admin to manage it.
3. Sign in to /admin with the admin email and the password from the log.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in SYLIUS_PUBLIC_URL with your ZimaOS IP address before you install, or links in emails point to a wrong address. The admin panel is at /admin. Sign in with ADMIN_EMAIL and the password made on the first start, shown in the app's log and saved in /DATA/AppData/sylius/data/secrets.env as ADMIN_PASSWORD (put Ice- in front of it).
