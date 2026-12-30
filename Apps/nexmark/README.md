---
site: https://github.com/DerKezorm/nexmark
source: https://github.com/DerKezorm/nexmark
screenshots: [Link, Recent changes, Watched page]
keywords: [bookmarks, links, price watch, change detection, read later, archive, Linkwarden]
variables:
  - name: NEXMARK_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXMARK_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexmark, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXMARK_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXMARK_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXMARK_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexmark

nexmark collects your links in lists and tells you when a page, a price or a word on it changes, or when the page is gone. It keeps an archived copy of each page, and a browser extension adds links in one click.

## Features

- Links collected in lists
- Notices when a page or a price changes
- Watch for a word on a page
- Archived copy when a page is gone
- Browser extension to save links
- No AI and no outside service

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8646 in your browser.
2. Open the nexmark log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexmark made for itself on first start. More settings are in the Variables tab; add them in the app settings.
