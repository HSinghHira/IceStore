---
site: https://qloapps.com
source: https://github.com/Qloapps/QloApps
screenshots: [Booking website, Back office dashboard]
keywords: [hotel, booking engine, reservations, property management, hospitality, guest house, bed and breakfast, Booking.com, Cloudbeds]
services:
  - { name: Booking website, path: /, icon: globe }
---

# QloApps

QloApps is a hotel reservation system and booking engine. It gives your hotel or guest house its own booking website and a back office to run rooms, rates, bookings, guests and payments. MySQL is inside the container, with a password made for this install.

## Features

- Booking website with room search, availability and online checkout
- Back office for rooms, room types, prices, seasons and extra services
- Front desk tools: bookings, check-in and check-out, guests and invoices
- Several hotels in one install
- Payment modules, taxes, coupons and email notifications
- Many languages and currencies

## How to use

1. Open QloApps from your dashboard. The installer opens.
2. Follow its steps. On the database step, type the details from the app's logs, in the box marked CREDENTIALS.
3. When it says it is done, restart QloApps in your dashboard.
4. Open the admin address from the CREDENTIALS box in the logs and sign in with the email and password you picked.

## Before you install

Nothing needs to be set first. The first start takes a minute or two while MySQL is prepared.

**Run the installer from the address you will always use**, like `http://[ZIMAOS-IP-ADDRESS]:7469` with your ZimaOS IP, or your domain behind a reverse proxy. QloApps saves that address and sends every visitor to it; to change it later, go to Preferences > SEO & URLs in the back office.

On the installer's database step use the values from the CREDENTIALS box in the app's logs: database server `127.0.0.1`, database name `qloapps`, login `qloapps` and the password made for this install (it is also in `secrets.env` in the app's data folder).

QloApps only lets you into the back office after its `install` folder is removed and its `admin` folder has a secret name. Restart the app once the installer is done: the start script does both and shows the new admin address in the CREDENTIALS box.

Your shop files live in the app's data folder (`www`), so settings, pictures and modules survive updates. A newer image does not overwrite them; upgrade QloApps itself from its back office.
