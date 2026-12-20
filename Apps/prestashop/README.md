---
site: https://prestashop-project.org/
source: https://github.com/PrestaShop/PrestaShop
keywords: [e-commerce, online shop, store, shopping cart, Shopify, WooCommerce]
screenshots: [Back office dashboard]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_PASSWD
    group: First install
    default: ""
    description: >-
      The admin's password. Empty makes one for you (shown in the
      logs).
  - name: PS_LANGUAGE
    group: First install
    default: "en"
    description: >-
      Shop language, like fr or de.
  - name: PS_COUNTRY
    group: First install
    default: "GB"
    description: >-
      Shop country code, like FR or US.
  - name: PS_ALL_LANGUAGES
    group: First install
    default: "0"
    description: >-
      Set 1 to install all languages.
  - name: PS_ENABLE_SSL
    group: First install
    default: "0"
    description: >-
      Set 1 when the shop is served over https.
  - name: PS_FOLDER_ADMIN
    group: First install
    default: ""
    description: >-
      The admin folder name. Empty makes a random one (shown in the
      logs).
  - name: DB_PREFIX
    group: First install
    default: "ps_"
    description: >-
      Table name prefix.
  - name: PS_DEMO_MODE
    group: General
    default: "0"
    description: >-
      Set 1 for demo mode.
---

# PrestaShop

PrestaShop is an e-commerce platform for building an online shop. Add products with variants, take orders and payments, manage stock, customers, shipping and taxes, and pick from thousands of themes and modules. It installs itself on the first start, with MariaDB built in.

## Features

- Products, combinations, categories and stock
- Orders, invoices, customers and carts
- Payment, shipping and tax rules for many countries
- Themes and thousands of modules
- Multi-language and multi-currency

## How to use

1. Replace [ZIMAOS-IP-ADDRESS] in PS_DOMAIN with your ZimaOS IP.
2. Open the app's logs and find the box marked CREDENTIALS with the shop and admin page addresses.
3. Sign in to the admin page and add your products.

## Before you install

Set PS_DOMAIN to your ZimaOS IP and port (or your domain) before the first start; PrestaShop installs itself for that address and redirects every visitor to it.

The admin page lives at a random folder for safety; its address, email and password are in the app's logs (the box marked CREDENTIALS).

The first start installs the shop and takes a few minutes.
