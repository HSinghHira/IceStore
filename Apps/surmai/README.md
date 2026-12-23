---
site: https://github.com/rohitkumbhar/surmai
source: https://github.com/rohitkumbhar/surmai
screenshots: [Trips, Itinerary, Organization]
keywords: [travel, trip planner, itinerary, family, bookings, flights, TripIt]
services:
  - { name: Web App, path: /, icon: globe }
  - { name: PocketBase admin, path: /_/, icon: grid }
variables:
  - name: SURMAI_DB_BKP_ENABLED
    group: Backup
    default: "false"
    description: >-
      true copies the database with Litestream, set up in
      /etc/litestream.yml.
  - name: SURMAI_DEMO_MODE
    group: Other
    default: "false"
    description: >-
      true fills Surmai with demo trips.
---

# Surmai

Surmai is a travel organiser for you and your family. Keep every trip in one place with flights, trains, hotels, rentals and activities, attach tickets and documents, and share trips with the people going with you.

## Features

- Trips with flights, trains, stays, car rentals and activities
- Attach tickets, PDFs and documents
- Share a trip with family members
- A day by day plan and a map
- Airport and airline lookups built in
- Works offline on your phone as a web app

## How to use

1. Open Surmai from the your dashboard.
2. Sign in with the email and password from the log.
3. Make a trip and add your bookings.

## Before you install

Nothing needs to be set. Each install makes its own admin password on first start; it is shown in the log (ZimaOS app settings) with your email, and saved in the data folder. The same email and password open the PocketBase admin at `/_/`.
