---
site: https://github.com/DerKezorm/nextime
source: https://github.com/DerKezorm/nextime
screenshots: [Today, Week, Month]
keywords: [calendar, CalDAV, family calendar, Google Calendar, iCloud, events, schedule]
variables:
  - name: NEXTIME_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXTIME_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nextime, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXTIME_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXTIME_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXTIME_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nextime

nextime is a calendar for families and small groups on your own server. Make calendars and share them with members and guests, read and write your iCloud, Google and CalDAV accounts, and sync everything to iPhones and Android phones with CalDAV.

## Features

- Calendars shared with members and guests
- Day, week and month views
- Reads and writes iCloud, Google and CalDAV
- CalDAV sync for iPhone and Android
- Birthdays and holidays
- Coming up list

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8654 in your browser.
2. Open the nextime log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nextime made for itself on first start. More settings are in the Variables tab; add them in the app settings.
