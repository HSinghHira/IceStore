---
source: https://github.com/1ps3/folio
keywords: [ebooks, EPUB, PDF, reader, Send to Kindle, Calibre, bookshelf, Kavita]
variables:
  - name: FOLIO_PASSWORD
    group: Sign-in
    default: ""
    description: >-
      A password that turns on sign-in.
  - name: FOLIO_TRUST_PROXY
    group: Network
    default: ""
    description: >-
      Your reverse proxy IP or range.
  - name: FOLIO_ALLOWED_ORIGINS
    group: Network
    default: ""
    description: >-
      Public origins like https://books.example.com.
  - name: KINDLE_EMAIL
    group: Kindle
    default: ""
    description: >-
      Your @kindle.com address for Send to Kindle.
  - name: SMTP_HOST
    group: Kindle
    default: ""
    description: >-
      SMTP server, like smtp.gmail.com.
  - name: SMTP_PORT
    group: Kindle
    default: "587"
    description: >-
      SMTP port.
  - name: SMTP_USER
    group: Kindle
    default: ""
    description: >-
      SMTP user name.
  - name: SMTP_PASS
    group: Kindle
    default: ""
    description: >-
      SMTP password or app password.
  - name: SMTP_FROM
    group: Kindle
    default: ""
    description: >-
      A sender address approved in your Amazon account.
---

# Folio

Folio is a calm reading app for your own books. Put EPUB and PDF files on its shelves, read them in the browser with your place saved, find free classics from public catalogs, and send books to your Kindle by email. It can also pass new books to Calibre-Web-Automated.

## Features

- Shelves for EPUB and PDF books
- Reader that remembers your place
- Search free public catalogs
- Send to Kindle by email
- Watch folder and Calibre-Web-Automated hand-off

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8720.
2. Add a book, or open one from /DATA/Books.
3. Start reading.

## Before you install

Folio has no password by default. Set FOLIO_PASSWORD in the app settings to turn on sign-in. More settings are in the Variables tab; add them in the app settings.
