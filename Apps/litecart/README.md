---
site: https://www.litecart.net/
source: https://github.com/litecart/litecart
keywords: [ecommerce, online shop, store, shopping cart, PHP, Shopify, WooCommerce, OpenCart]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: COUNTRY_CODE
    group: Shop
    default: ""
    description: >-
      Your store's country as a two-letter code, like NZ or DE. Used only on the very first start; change it later under Settings.
---

# LiteCart

LiteCart is a small, quick online shop in PHP. The storefront has categories, brands, search, a cart and a one-page checkout; the admin covers products with options and stock, orders, customers, campaigns, taxes, currencies and languages, plus payment, shipping and order modules. vMods change the code without touching core files, so updates stay easy. LiteCart follows the address you open it at, so it needs no URL setting. MariaDB is inside the app.

## Features

- Storefront with categories, brands, search and one-page checkout
- Products with options, stock and campaigns
- Orders, customers and newsletters
- Taxes, currencies, languages and geo zones
- Payment, shipping and order total modules
- vMods to change the shop without editing core files

## How to use

1. Open the admin at /admin and sign in as admin with the password from the CREDENTIALS box in the app's log.
2. Under Settings set your store's name, email, country and mail server.
3. Replace the demo products under Catalog, then set up payment and shipping under Modules.

## Before you install

LiteCart installs itself on first start with demo products. Sign in to the admin at `/admin` as `admin` with the password from the CREDENTIALS box in the app's log. Set your store's country, email and mail server under Settings. MariaDB runs inside the app.
