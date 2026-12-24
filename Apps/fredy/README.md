---
site: https://fredy.orange-coding.net
source: https://github.com/orangecoding/fredy
screenshots: [Dashboard, Map, Listings, Listing details]
keywords: [real estate, flat search, apartment, house hunting, rental, listings, ImmoScout24, notifications]
services:
  - { name: Web page, path: /, icon: globe }
---

# Fredy

Fredy watches real estate sites like ImmoScout24, Immowelt, Kleinanzeigen, WG-Gesucht, willhaben, idealista and Funda for new flats and houses that match your search. When a new listing shows up, it sends it to you on Telegram, Slack, email, ntfy, Discord and more, so you are among the first to call. Everything is set up in the web page.

## Features

- Watches 38 property sites in nine countries
- Sends new listings to Telegram, Slack, email, ntfy, Gotify, Discord, Pushover, webhooks and more
- Drops the same flat listed on several sites
- Map and dashboard of the listings it found
- Travel times from your own addresses
- Several users, passkeys and backups

## How to use

1. Open Fredy and sign in with admin / admin.
2. Change the admin password right away.
3. Add a notification, then a job with the search pages to watch.

## Before you install

Fredy starts with the user name **admin** and the password **admin**. Open `http://[ZIMAOS-IP-ADDRESS]:7650`, sign in and change the password first; Fredy warns about it in its log until you do. All settings (notifications, searches, users) are made in the web page, so there are no variables to set. Forgot the password? Click **Forgot password/passkey?** and read the one-time code in the app's logs.
