---
site: https://discount-bandit.cybrarist.com
source: https://github.com/Cybrarist/Discount-Bandit
screenshots: [Edit product, Products, Links]
keywords: [price tracker, price alerts, deals, Amazon, eBay, Walmart, shopping, camelcamelcamel, Keepa]
services:
  - { name: Web page, path: /, icon: globe }
variables:
  - name: CRON
    group: Price checks
    default: "*/5 * * * *"
    description: >-
      How often the price checks run, as a cron line. The default checks
      every 5 minutes.
  - name: EXCHANGE_RATE_API_KEY
    group: Price checks
    default: ""
    description: >-
      API key from exchangerate-api.com, to convert prices between
      currencies.
  - name: THEME_COLOR
    group: Look
    default: "Red"
    description: >-
      Main colour of the web page, like Red, Blue, Green, Amber or Purple.
  - name: APP_TIMEZONE
    group: Look
    default: ""
    description: >-
      Time zone of the dates shown. Blank uses your ZimaOS time zone.
  - name: APP_KEY
    group: Server
    default: ""
    description: >-
      Laravel app key. Made on the first start and kept in the database
      folder; don't change it afterwards.
---

# Discount Bandit

Discount Bandit watches the prices of products you want on Amazon, eBay, Walmart, Argos, Noon and many more stores. It checks them on a schedule, keeps a price history and tells you when the price drops below your target, through ntfy, Gotify, Telegram, Discord, Pushover, Apprise and others. It runs with a built-in SQLite database.

## Features

- Track one product across several stores and countries
- Price history charts
- Alerts when a price drops, hits a target or a product is back in stock
- Notifications through ntfy, Gotify, Telegram, Discord, Pushover, Apprise and more
- Several users, groups of products, currency conversion

## How to use

1. Set APP_URL to your ZimaOS IP before installing.
2. Open Discount Bandit and register: the first account is the admin.
3. Add a product with its store links and your target price.

## Before you install

**You must set `APP_URL` first.** It starts as `http://[ZIMAOS-IP-ADDRESS]:7664`: replace `[ZIMAOS-IP-ADDRESS]` with your ZimaOS IP, like `http://192.168.1.20:7664`. The pages load their styles and scripts from this address.

The first start takes about 2 minutes (database setup and caches). Then open the page and click **Register**: the first account becomes the admin and sign-up closes after it. Notification channels are set per user in the web page. The Laravel APP_KEY is made on the first start and kept in the database folder. Upstream's MySQL option is not needed; the app uses SQLite here.
