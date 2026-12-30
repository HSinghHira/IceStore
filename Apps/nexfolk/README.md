---
site: https://github.com/DerKezorm/nexfolk
source: https://github.com/DerKezorm/nexfolk
screenshots: [Contacts, Birthdays, Edit contact]
keywords: [contacts, address book, CardDAV, birthdays, family, vCard, Google Contacts]
variables:
  - name: NEXFOLK_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXFOLK_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexfolk, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXFOLK_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXFOLK_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXFOLK_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexfolk

nexfolk keeps the contacts of a family or small group on your own server. Each person can have several address books and share them with members to read or to change. Birthdays are always in view, and a CardDAV account syncs it all to iPhones and Android phones.

## Features

- Several address books per person
- Share address books to read or to change
- Birthdays in view, with reminders
- CardDAV sync for iPhone and Android
- Groups, labels and favorites
- Import and export as vCard

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8644 in your browser.
2. Open the nexfolk log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexfolk made for itself on first start. More settings are in the Variables tab; add them in the app settings.
