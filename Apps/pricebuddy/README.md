---
site: https://pricebuddy.jez.me
source: https://github.com/jez500/pricebuddy
screenshots: [Watchlist, Product prices, Price insights]
keywords: [price tracker, price alerts, shopping, deals, price history, CamelCamelCamel, Keepa]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: SCRAPER_BASE_URL
    group: Scraping
    default: ""
    description: >-
      The address of a seleniumbase-scrapper container, for stores that
      need a real browser. Plain page fetching works without it.
  - name: SCRAPER_ALLOW_PRIVATE_HOSTS
    group: Scraping
    default: "false"
    description: >-
      true lets PriceBuddy fetch pages on your home network.
  - name: DEFAULT_STORES_COUNTRY
    group: Stores
    default: "all"
    description: >-
      The country whose ready-made stores are added on first start, like
      au, us or uk.
  - name: AFFILIATE_ENABLED
    group: General
    default: ""
    description: >-
      true adds the developer's affiliate tags to store links to support
      the project.
  - name: APP_USER_NAME
    group: Accounts
    default: "Admin"
    description: >-
      The name of the first account.
---

# PriceBuddy

PriceBuddy watches the prices of products you care about on the online stores you choose. It keeps the price history, shows the cheapest store, and sends a notification when a price falls below your target.

## Features

- Add a product by pasting its link from a store
- Track one product across many stores
- Price history charts, lows, highs and averages
- Target prices with notifications by email, Pushover, Gotify, ntfy and more
- Ready-made store settings for many countries, or add your own
- Tags, a watchlist and several users
- MariaDB inside; no other containers

## How to use

1. Start PriceBuddy and open the app log.
2. Copy the email and password from the CREDENTIALS box and sign in.
3. Paste a product link from a store and set your target price.

## Before you install

After the first start, open the app log and find the CREDENTIALS box. It has the email and password for the first account.
