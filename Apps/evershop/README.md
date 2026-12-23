---
site: https://evershop.io
source: https://github.com/evershopcommerce/evershop
screenshots: [Order in the admin and the shop on a phone, Admin dashboard]
keywords: [ecommerce, shop, store, products, orders, Shopify, WooCommerce]
services:
  - { name: Shop, path: /, icon: globe }
  - { name: Admin, path: /admin, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: First start
    default: "admin@example.com"
    description: >-
      The email of the first admin. Only used on the very first start.
  - name: ADMIN_NAME
    group: First start
    default: "Admin"
    description: >-
      The name of the first admin.
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin password. Empty: one is made and shown in the log.
  - name: IMAGE_ALLOWED_HOSTS
    group: Images
    default: ""
    description: >-
      Other sites whose pictures EverShop may resize, split by commas.
  - name: JWT_ADMIN_TOKEN_EXPIRY
    group: Security
    default: "900"
    description: >-
      Seconds an admin sign-in token lasts.
  - name: JWT_CUSTOMER_TOKEN_EXPIRY
    group: Security
    default: "1800"
    description: >-
      Seconds a customer sign-in token lasts.
---

# EverShop

EverShop is an open source e-commerce platform. Add products, categories and coupons in a clean admin, take orders and payments, and sell from a fast shop front you can theme and extend.

## Features

- Products with variants, categories and collections
- Orders, shipping and invoices
- Coupons and promotions
- Stripe, PayPal and cash on delivery
- Customers and accounts
- Themes, extensions and a GraphQL API

## How to use

1. Open the EverShop log in the ZimaOS app settings and copy the admin email and password.
2. Open your shop at /admin and sign in.
3. Add your products, then open the shop front.

## Before you install

Replace `[ZIMAOS-IP-ADDRESS]` in `EVERSHOP_HOME_URL` with your ZimaOS IP address before you install; the admin sign-in calls that address. This is an all-in-one build: EverShop and PostgreSQL run in one container. On first start it makes the admin and shows the login in the log.
