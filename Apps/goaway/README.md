---
site: https://github.com/pommee/goaway
source: https://github.com/pommee/goaway
screenshots: [Dashboard, Query log, Clients]
keywords: [dns, ad blocker, pi-hole, adguard, privacy, trackers, network]
services:
  - { name: Web App, path: /, icon: globe }
---

# GoAway

GoAway is a DNS server that blocks ads, trackers and bad sites for your whole network, like Pi-hole. Point your router or devices at it, then see every query and blocked domain on its dashboard.

## Features

- Blocks ads and trackers with block lists
- A dashboard of queries, clients and blocked domains
- Your own allow and block rules
- Local names for your devices
- DNS over TLS and HTTPS upstreams
- Logs you can search

## How to use

1. Open the GoAway log in the ZimaOS app settings and copy the admin password.
2. Open GoAway and sign in as admin.
3. Set your router DNS to your ZimaOS address so every device uses GoAway.

## Before you install

Nothing needs to be set. GoAway publishes DNS on port 53, so stop any other DNS app first. On first start it writes a made admin password to its log. Point your router DNS at your ZimaOS to use it.
