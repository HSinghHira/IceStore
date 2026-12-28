---
site: https://solidus.io
source: https://github.com/solidusio/solidus
keywords: [e-commerce, online shop, storefront, Ruby on Rails, shopping cart, Shopify, Spree]
variables:
  - name: ADMIN_PASSWORD
    group: Admin
    default: ""
    description: >-
      Password for the first admin user, used only when that user is made. Blank
      makes one.
  - name: SOLIDUS_SAMPLE_DATA
    group: Store
    default: "true"
    description: >-
      Loads Solidus's sample products on the first start. false starts an empty
      store.
  - name: RAILS_FORCE_SSL
    group: Network
    default: "false"
    description: >-
      true sends every visitor to https. Set it only behind a reverse proxy with
      HTTPS.
---

# Solidus

Solidus is an open source e-commerce platform built on Ruby on Rails, used by brands that want full control of their store. This app runs a complete store made with Solidus's own installer, with the starter storefront for shoppers and the admin for products, variants, stock, orders, payments, shipping, taxes, promotions and customers. It starts with Solidus's sample products so you can try it right away.

## Features

- Storefront with cart, checkout and customer accounts
- Admin for products, variants, stock and orders
- Shipping methods, zones and taxes
- Promotions and coupon codes
- Returns, refunds and store credit
- Many payment gateways through extensions

## How to use

1. Open /admin and sign in with ADMIN_EMAIL and the password from the log.
2. Look at the sample products, then add your own under Products.
3. Set up payment, shipping and taxes before you sell.

## Before you install

The admin is at /admin. Sign in with ADMIN_EMAIL and the password made on the first start, shown in the app's log and saved in /DATA/AppData/solidus/data/secrets.env as ADMIN_PASSWORD (put Ice- in front of it). The store starts with Solidus's sample products. Set SOLIDUS_SAMPLE_DATA to false before the first start for an empty store.
