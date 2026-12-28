---
site: https://medusajs.com
source: https://github.com/medusajs/medusa
screenshots: [Order details, Product in the admin, Inventory by location]
keywords: [e-commerce, headless commerce, online shop, admin dashboard, Node.js, Shopify, commercetools]
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the first admin user, used only when that user is made. Blank
      makes one.
  - name: STORE_CORS
    group: Network
    default: ""
    description: >-
      Addresses of storefronts allowed to call the Store API, comma separated.
      Blank allows MEDUSA_PUBLIC_URL and http://localhost:8000.
  - name: ADMIN_CORS
    group: Network
    default: ""
    description: >-
      Addresses allowed to call the Admin API, comma separated. Blank allows
      MEDUSA_PUBLIC_URL.
  - name: AUTH_CORS
    group: Network
    default: ""
    description: >-
      Addresses allowed to sign in, comma separated. Blank allows
      MEDUSA_PUBLIC_URL and http://localhost:8000.
  - name: COOKIE_SECURE
    group: Network
    default: "false"
    description: >-
      true marks the sign-in cookie https only. Set it when a reverse proxy with
      HTTPS is in front of Medusa.
---

# Medusa

Medusa is an open source commerce platform for building online stores and other commerce apps. It gives you products, orders, customers, carts, payments, fulfillment, regions, taxes and promotions as building blocks, a modern admin dashboard to run the store, and Store and Admin APIs for any storefront, app or point of sale. The IceStore version starts with Medusa's demo store so you can try it right away.

## Features

- Admin dashboard for products, orders and customers
- Store and Admin REST APIs for any storefront
- Regions, currencies, taxes and shipping
- Promotions, price lists and gift cards
- Inventory across many locations
- Extend it with modules, workflows and plugins

## How to use

1. Set MEDUSA_PUBLIC_URL to http://<your ZimaOS IP>:8496 in the app settings.
2. Open /app and sign in with the admin email and the password from the log.
3. Look at the demo products and orders, then connect a storefront to the Store API.

## Before you install

Replace [ZIMAOS-IP-ADDRESS] in MEDUSA_PUBLIC_URL with your ZimaOS IP address before you install. The admin dashboard only signs in from that address. The admin dashboard is at /app. Sign in with ADMIN_EMAIL and the password made on the first start, shown in the app's log and saved in /DATA/AppData/medusajs/data/secrets.env as ADMIN_PASSWORD (put Ice- in front of it).
