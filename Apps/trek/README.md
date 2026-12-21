---
source: https://github.com/liketrek/TREK
keywords: [trip planner, travel, maps, budgets, packing list, TripIt, Wanderlog]
screenshots: [Trips and maps, Shared list with map, Phone app]
services:
  - { name: Web App, path: /, icon: globe }
variables:
  - name: ADMIN_EMAIL
    group: First start
    default: ""
    description: >-
      The first admin's email. Empty lets TREK make one (shown in
      the logs).
  - name: ADMIN_PASSWORD
    group: First start
    default: ""
    description: >-
      The first admin's password. Empty lets TREK make one (shown in
      the logs).
  - name: ENCRYPTION_KEY
    group: Security
    default: ""
    description: >-
      Empty uses the key TREK made on first start (in the data
      folder). Never change it later.
  - name: ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Extra addresses TREK is opened at, like
      https://trips.example.com.
  - name: TRUST_PROXY
    group: Network
    default: ""
    description: >-
      Set 1 when TREK is behind a reverse proxy.
---

# TREK

TREK is a travel planner you host yourself. Plan trips day by day on a map, add places, bookings and notes, split the budget, keep packing lists and documents, and plan together with friends in real time. Import bookings from confirmation emails and PDFs.

## Features

- Day-by-day itineraries on an interactive map
- Places, bookings, flights and hotels in one plan
- Shared budgets with expense splitting
- Packing lists, documents and notes
- Real-time collaboration and sharing

## How to use

1. Open the app's logs and copy the admin login TREK printed on first start.
2. Sign in and make your first trip.
3. Invite friends to plan with you.

## Before you install

TREK makes its own encryption key and first admin on the first start; the admin login is printed in the app's logs.

COOKIE_SECURE is false so you can sign in over http on your home network. Set it to true once TREK is behind https.
