---
site: https://github.com/DerKezorm/nexdiary
source: https://github.com/DerKezorm/nexdiary
screenshots: [Today, A day, Journal]
keywords: [diary, journal, Day One, notes, family, private, writing]
variables:
  - name: NEXDIARY_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXDIARY_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexdiary, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXDIARY_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXDIARY_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXDIARY_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexdiary

nexdiary is a diary for the family on your own server. Jot notes down during the day and write the page in the evening. Each diary is encrypted for its person, with a second factor, and single days can be shared with others.

## Features

- A page for every day with notes and photos
- Quick notes during the day
- Encrypted for each person
- Second factor at sign-in
- Share single days with others
- Tags, search and statistics

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8643 in your browser.
2. Open the nexdiary log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexdiary made for itself on first start. More settings are in the Variables tab; add them in the app settings.
