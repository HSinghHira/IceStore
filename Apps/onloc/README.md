---
site: https://onloc.app
source: https://github.com/onloc-app/onloc
keywords: [location, device tracking, find my phone, GPS, map, Find My, Google Find My Device, Life360]
services:
  - { name: Web page, path: /, icon: globe }
---

# Onloc

Onloc shows where your devices are on a map, like Find My, but on your own server. Install the Onloc app on your phones, point it at this address, and see their locations and history in the browser. PostgreSQL runs inside the app.

## Features

- Live location of your devices on a map
- Location history for each device
- Ring a lost device from the web page
- Several users, each with their own devices
- Your location data stays on your server

## How to use

1. Open Onloc and make your account.
2. Install the Onloc app on your phone and enter this server's address.
3. Sign in on the phone and watch it appear on the map.

## Before you install

Make your account on the first visit; the first account becomes the admin. Phones connect to the same address, so to track them away from home, put Onloc behind a domain with HTTPS or reach it over a VPN.
