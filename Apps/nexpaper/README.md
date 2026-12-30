---
site: https://github.com/DerKezorm/nexpaper
source: https://github.com/DerKezorm/nexpaper
screenshots: [Archive, Inbox, Document]
keywords: [documents, paperless, Paperless-ngx, scanner, OCR, filing, household, archive]
variables:
  - name: NEXPAPER_SETUP_TOKEN
    group: Setup
    default: ""
    description: >-
      Your own setup code for the first account, at least 16
      characters. Empty means a code is written to the log.
  - name: NEXPAPER_PUBLIC_URL
    group: Address
    default: ""
    description: >-
      The address people use to reach nexpaper, for links and
      sign-in providers. It can also be set in the app.
  - name: NEXPAPER_TRUSTED_PROXIES
    group: Address
    default: ""
    description: >-
      The address or network of your reverse proxy, so the real
      visitor address is used.
  - name: NEXPAPER_SECRET_KEY
    group: Security
    default: ""
    description: >-
      The key that protects sign-ins and stored passwords. Empty
      means it is made on first start in /data/secret.key.
  - name: NEXPAPER_COOKIE_SECURE
    group: Security
    default: "auto"
    description: >-
      Set on when you reach the app only through an https proxy.
---

# nexpaper

nexpaper is a filing cabinet for the papers of a household or a small firm, on your own server. It is a simpler Paperless-ngx: upload a scan or a photo, and it reads the text so you can find it again. It has an inbox, vaults per person and an import from Paperless-ngx.

## Features

- Upload scans, PDFs and phone photos
- Text recognition and full search
- An inbox for new papers
- Vaults for each person
- Sender, date, amount and tags on every paper
- Import from Paperless-ngx

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8647 in your browser.
2. Open the nexpaper log in the ZimaOS app settings and copy the setup code.
3. Type the setup code and make your account. The first account runs the server.

## Before you install

Nothing needs to be set before you install. The setup code for the first account is in the app log. Back up the data folder. It holds the database and the key nexpaper made for itself on first start. More settings are in the Variables tab; add them in the app settings.
