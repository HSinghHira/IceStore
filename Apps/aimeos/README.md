---
site: https://aimeos.org
source: https://github.com/aimeos/aimeos
screenshots: [Shop front page, Admin dashboard]
keywords: [e-commerce, online shop, webshop, Laravel, PHP, Shopify, WooCommerce, Magento]
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the first administrator, used only when that account is made.
      Blank makes one.
  - name: AIMEOS_DEMO_DATA
    group: Shop
    default: "true"
    description: >-
      true fills the shop with demo products on the first start; false starts
      empty.
  - name: APP_NAME
    group: Shop
    default: "Aimeos"
    description: >-
      Name of the shop.
  - name: SHOP_REGISTRATION
    group: Shop
    default: "false"
    description: >-
      true lets customers make accounts.
  - name: SHOP_MULTILOCALE
    group: Shop
    default: "false"
    description: >-
      true adds the language and currency to the address, for shops in many
      languages.
  - name: MAIL_HOST
    group: Email
    default: ""
    description: >-
      Mail server for order emails.
  - name: MAIL_PORT
    group: Email
    default: "587"
    description: >-
      Port of the mail server.
  - name: MAIL_USERNAME
    group: Email
    default: ""
    description: >-
      User name for the mail server.
  - name: MAIL_PASSWORD
    group: Email
    default: ""
    description: >-
      Password for the mail server.
  - name: MAIL_FROM_ADDRESS
    group: Email
    default: ""
    description: >-
      Sender address for emails from the shop.
---

# Aimeos

Aimeos is a full online shop on Laravel. It has a product catalog with categories, variants and bundles, a basket and checkout, customer accounts, vouchers, many payment and delivery options, and an admin panel for products, orders, customers, texts and media. It can run many shops, languages and currencies from one install, and is made to stay fast with very large catalogs.

## Features

- Product catalog with categories, variants and bundles
- Basket, checkout and customer accounts
- Admin panel for products, orders, customers and media
- Vouchers, discounts and many payment options
- Many languages, currencies and shops in one install
- JSON REST and GraphQL APIs

## How to use

1. Set APP_URL to http://<your ZimaOS IP>:8490 in the app settings.
2. Open the shop to see the demo products, then open /admin to manage it.
3. Sign in with the admin email and the password from the log.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in APP_URL with your ZimaOS IP address before you install, or links in the shop point to a wrong address. The admin panel is at /admin. Sign in with ADMIN_EMAIL and the password made on the first start, shown in the app's log and saved in /DATA/AppData/aimeos/data/secrets.env as ADMIN_PASSWORD (put Ice- in front of it).
