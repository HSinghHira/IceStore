---
site: https://github.com/shurco/mycart
source: https://github.com/shurco/mycart
screenshots: [Products, Edit a product, Orders, Settings]
keywords: [shop, e-commerce, shopping cart, digital downloads, Stripe, PayPal, litecart, Shopify, Gumroad]
services:
  - { name: Shop, path: /, icon: globe }
  - { name: Admin panel, path: /_/, icon: monitor }
---

# myCart

myCart (formerly litecart) is an open-source shopping cart in a single program with a built-in database. It has a clean shop for your customers and an admin panel to manage products, digital downloads, orders, pages and payments. It takes payments with Stripe, PayPal, Spectrocoin and crypto, supports free products, and comes in eight languages.

## Features

- Shop and admin panel in one small program
- Physical products and digital downloads
- Stripe, PayPal, Spectrocoin and crypto payments
- Free products without a payment provider
- Your own logo, favicon and pages
- Eight languages
- SQLite built in, PostgreSQL optional

## How to use

1. Open myCart. The first visit shows the install page: type an admin email, a password and your shop's address.
2. Sign in to the admin panel at /_/ and add your products.
3. Set up a payment provider under Settings.

## Before you install

**Open the app right after installing**: the first visit shows the install page, and whoever fills it in first becomes the admin. Type an admin email, a password (6 to 72 characters) and your shop's address. The admin panel is at `/_/`. It runs as root (`user: "0:0"`) so it can write the data folders ZimaOS makes.
