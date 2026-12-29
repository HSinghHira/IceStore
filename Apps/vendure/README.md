---
site: https://vendure.io
source: https://github.com/vendurehq/vendure
screenshots: [Roles, Channels]
keywords: [ecommerce, headless commerce, online shop, GraphQL, Shopify, Medusa, store, Node.js]
variables:
  - name: SUPERADMIN_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      Password of the superadmin user, used only when the database is first made.
      Blank uses the one made on the first start.
  - name: ASSET_URL_PREFIX
    group: Assets
    default: ""
    description: >-
      Public address of product images, for example
      https://shop.example.com/assets/. Blank works out the address from each
      request.
  - name: VENDURE_DISABLE_TELEMETRY
    group: Privacy
    default: "true"
    description: >-
      true turns off Vendure's anonymous usage data.
  - name: CORS_ORIGINS
    group: Storefront
    default: ""
    description: >-
      Browser origins of your storefronts that may call the APIs, comma separated,
      for example https://shop.example.com.
---

# Vendure

Vendure is an open-source headless commerce platform built with TypeScript and Node.js. Manage products, variants, stock, prices, customers, orders, promotions and shipping in its dashboard, and build any storefront on its Shop GraphQL API. This app runs a new Vendure server (made with Vendure's own project creator) with SQLite, the job worker and the dashboard, ready for your storefront.

## Features

- Products, variants, collections and facets
- Orders, customers, payments and shipping
- Promotions, taxes and multiple currencies
- Channels for several shops or markets
- Shop and Admin GraphQL APIs
- Dashboard with roles and permissions

## How to use

1. Open the dashboard and sign in as superadmin with the password from the app's log.
2. Add your products, shipping methods and payment methods.
3. Build a storefront on the Shop API at /shop-api, or start from a Vendure storefront starter.

## Before you install

Sign in as superadmin. The password is made on the first start, shown in the app's log and kept in /DATA/AppData/vendure/data/.env (open it with the Files app). Emails are not sent until you set up an email transport; they are saved in the data folder.
