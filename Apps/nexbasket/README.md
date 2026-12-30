---
site: https://github.com/DerKezorm/nexbasket
source: https://github.com/DerKezorm/nexbasket
screenshots: [Lists, Add items, Statistics, Phone]
keywords: [shopping list, groceries, family, Bring, AnyList, household, lists]
variables:
  - name: NEXBASKET_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXBASKET_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexbasket, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXBASKET_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXBASKET_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXBASKET_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexbasket

nexbasket keeps the shopping lists of a family or a small group on your own server, in place of Bring. Type what you need and the right picture finds itself. Lists are shared with the other accounts and change on every phone and computer at once.

## Features

- Shopping lists shared with your family
- Pictures for items found as you type
- Changes show on every device at once
- Suggestions from what you bought before
- Statistics on what was bought and by whom
- Works in the browser on phones and computers

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8637 in your browser.
2. Open the nexbasket log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexbasket made for itself on first start. More settings are in the Variables tab; add them in the app settings.
