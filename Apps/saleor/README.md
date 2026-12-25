---
site: https://saleor.io/
source: https://github.com/saleor/saleor
screenshots: [Order in the dashboard]
keywords: [e-commerce, online store, shop, headless commerce, GraphQL, Shopify, orders, products]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: Admin
    default: "admin@example.com"
    description: >-
      The email of the first admin account. Only used on the first start.
  - name: DEFAULT_FROM_EMAIL
    group: Email
    default: "noreply@example.com"
    description: >-
      The sender address for Saleor emails.
  - name: EMAIL_URL
    group: Email
    default: ""
    description: >-
      Your mail server as a URL, like smtp://user:password@smtp.example.com:587/?tls=True.
  - name: DEFAULT_CURRENCY
    group: Store
    default: "USD"
    description: >-
      The default currency.
  - name: DEFAULT_COUNTRY
    group: Store
    default: "US"
    description: >-
      The default country code.
  - name: ALLOWED_CLIENT_HOSTS
    group: Server
    default: ""
    description: >-
      The hosts of your storefronts, comma separated. Blank: this app's own host.
  - name: HTTP_IP_FILTER_ENABLED
    group: Server
    default: ""
    description: >-
      Set to true to block webhooks to private network addresses.
---

# Saleor

Saleor is an open source, headless e-commerce platform. Manage products, variants, stock, orders, customers, discounts and gift cards in the dashboard, and build your storefront on its GraphQL API. It supports many channels, currencies, languages and warehouses. PostgreSQL and Redis run inside this one app.

## Features

- Products, variants, categories and collections
- Orders, payments, refunds and gift cards
- Many channels, currencies, languages and warehouses
- Discounts, vouchers and promotions
- GraphQL API and webhooks for your storefront
- Apps and plugins to extend it

## How to use

1. Open the app log. The CREDENTIALS box shows the admin email and password.
2. Open the dashboard and sign in with them.
3. Make a channel, a warehouse and your first product.
4. Point your storefront at the API: http://[ZIMAOS-IP-ADDRESS]:7827/graphql/

## Before you install

The admin email and password are made on the first start and shown in the CREDENTIALS box in the app log.
