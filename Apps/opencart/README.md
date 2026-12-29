---
site: https://www.opencart.com/
source: https://github.com/opencart/opencart
screenshots: [Admin dashboard, Products]
keywords: [ecommerce, online shop, store, shopping cart, PHP, Shopify, WooCommerce, PrestaShop]
services:
  - { name: Web page, path: /, icon: globe }
---

# OpenCart

OpenCart is a long-running open source online shop in PHP. The storefront has categories, filters, reviews, a wish list, a cart and checkout; the admin handles products with options and variants, stock, orders, returns, customers, coupons and reports. Many stores, currencies, languages and tax rules work out of the box, and thousands of extensions and themes add payment, shipping and more. MariaDB is inside the app.

## Features

- Storefront with categories, filters, reviews and checkout
- Products with options, variants, stock and downloads
- Orders, returns, customers and customer groups
- Coupons, vouchers, affiliates and reports
- Many stores, currencies, languages and tax rules
- Extensions and themes from the marketplace

## How to use

1. Set PUBLIC_URL to the address you open the shop at, like http://[ZIMAOS-IP-ADDRESS]:7530, before you install.
2. Open the admin at /admin and sign in as admin with the password from the CREDENTIALS box in the app's log.
3. Under System, Settings set your store's name, email and mail server, then replace the demo products under Catalog.

## Before you install

Set `PUBLIC_URL` to the address you open the shop at, like `http://[ZIMAOS-IP-ADDRESS]:7530`, with your ZimaOS address in it. OpenCart builds every link and image address from it; you can change it later and restart. The shop is installed on first start with demo products. Sign in to the admin at `/admin` as `admin` with the password from the CREDENTIALS box in the app's log. Email is set inside the admin under System, Settings. MariaDB runs inside the app.
